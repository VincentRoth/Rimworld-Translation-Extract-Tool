using System.Text;
using System.Text.RegularExpressions;
using System.Xml;

namespace TranslationExtractor;

/// <summary>
/// Active mods (ModsConfig.xml, read only) whose defs a mod P reaches without declaring them: an xpath of P matches one of
/// their defs (VacBarrier Enabler on every powered door, with thingClass inherited from DoorBase), or they build on a def P
/// patches by defName (Biosculpter Pod Variations: pods inheriting the vanilla BiosculpterPod that Selective Bioregeneration
/// patches). They are loaded with P in the "all conditions" pass; the keys P changes on their defs are written like any key
/// P patches on another mod (Patches_* files, "O avec P" folders in the sync).
/// Approximate on purpose: an xpath is reduced to the quoted literals of its predicates, matched against an index of the
/// defs of every active mod (defName, Name, ParentName, class names), with inheritance through Name/ParentName.
/// The index is cached per mod in out\_cache\defindex\ (rebuilt when a folder of the mod changes).
/// </summary>
static class AffectedMods
{
    public const int Max = 10;

    sealed class DefInfo
    {
        public string Mod = "", Type = "", DefName = "", Name = "", Parent = "";
        public string[] Tokens = Array.Empty<string>();
    }

    /// <summary>An xpath reduced to: def type, defName literals of the def step (any of), and literal groups (def step and
    /// deeper steps) to find in the def or its ancestors.</summary>
    sealed class XP
    {
        public string Type = "*";
        public string[] DefNames = Array.Empty<string>();
        public List<(bool all, string[] lits)> Groups = new();
    }

    static readonly Regex DefStep = new("^\\s*/?/?(?:Defs/)?([\\w.*]+)", RegexOptions.Compiled);

    static XP? ParseXPath(string x)
    {
        var m = DefStep.Match(x);
        if (!m.Success) return null;
        var type = m.Groups[1].Value;
        if (type != "*" && !type.EndsWith("Def", StringComparison.Ordinal)) return null;   // "/Defs", "Defs/li"...
        var xp = new XP { Type = type };
        int i = m.Index + m.Length;
        string rest = x[i..];
        if (i < x.Length && x[i] == '[')
        {
            int depth = 0, j = i;
            for (; j < x.Length; j++) { if (x[j] == '[') depth++; else if (x[j] == ']' && --depth == 0) break; }
            var step = x.Substring(i + 1, Math.Max(0, j - i - 1));
            rest = j + 1 < x.Length ? x[(j + 1)..] : "";
            xp.DefNames = DefNameLit.Matches(step).Select(mm => mm.Groups[1].Value).ToArray();
            var other = DefNameLit.Replace(step, "");
            var lits = Literal.Matches(other).Select(mm => mm.Groups[1].Value).Where(v => v.Length > 1).Distinct().ToArray();
            if (lits.Length > 0) xp.Groups.Add((!step.Contains(" or ", StringComparison.Ordinal), lits));
        }
        foreach (Match b in Bracket.Matches(rest))
        {
            var lits = Literal.Matches(b.Groups[1].Value).Select(mm => mm.Groups[1].Value).Where(v => v.Length > 1).Distinct().ToArray();
            if (lits.Length > 0) xp.Groups.Add((!b.Groups[1].Value.Contains(" or ", StringComparison.Ordinal), lits));
        }
        if (xp.DefNames.Length == 0 && xp.Groups.Count == 0) return null;   // too generic (Defs/ThingDef/comps)
        return xp;
    }

    sealed class ModIndex
    {
        public List<DefInfo> Defs = new();
        public HashSet<string> Refs = new(StringComparer.Ordinal);   // defNames the mod gives a Name to (by an attribute patch)
    }

    static readonly Regex Literal = new("[\"']([^\"']+)[\"']", RegexOptions.Compiled);
    static readonly Regex DefNameLit = new("defName\\s*=\\s*[\"']([^\"']+)[\"']", RegexOptions.Compiled);
    static readonly Regex Bracket = new("\\[([^\\[\\]]*)\\]", RegexOptions.Compiled);

    public static string ModsConfigPath() => Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.UserProfile),
        "AppData", "LocalLow", "Ludeon Studios", "RimWorld by Ludeon Studios", "Config", "ModsConfig.xml");

    public static List<ModMeta> Find(GameEnv env, ModMeta p, IEnumerable<ModMeta> loaded, string outRoot, Report rep)
    {
        var res = new List<ModMeta>();
        var cfg = ModsConfigPath();
        if (!File.Exists(cfg)) return res;
        var active = new List<string>();
        try
        {
            var d = new XmlDocument(); d.Load(cfg);
            foreach (XmlNode li in d.SelectNodes("/ModsConfigData/activeMods/li")!) active.Add(GameEnv.NormId(li.InnerText.Trim()));
        }
        catch { return res; }

        // xpaths of P (every folder, every condition)
        var pIdx = Build(env, p);
        var xpaths = XPathsOf(env, p);
        var parsed = new List<XP>();
        var pDefNames = new HashSet<string>(StringComparer.Ordinal);
        foreach (var x in xpaths)
        {
            foreach (Match m in DefNameLit.Matches(x)) pDefNames.Add(m.Groups[1].Value);
            var xp = ParseXPath(x);
            if (xp != null) parsed.Add(xp);
        }
        // P's own defs are not "other mods"
        pDefNames.ExceptWith(pIdx.Defs.Select(d => d.DefName));
        if (parsed.Count == 0 && pDefNames.Count == 0) return res;

        var loadedRoots = loaded.Select(m => m.Root).ToHashSet(StringComparer.OrdinalIgnoreCase);
        var indexes = new Dictionary<ModMeta, ModIndex>();
        var sw = System.Diagnostics.Stopwatch.StartNew();
        foreach (var m in env.Index.Where(m => m.Official)) indexes[m] = Load(env, m, outRoot);
        var activeSet = active.ToHashSet(StringComparer.OrdinalIgnoreCase);
        foreach (var id in active)
        {
            var m = env.FindByPackageId(id);
            if (m == null || m.Official || indexes.ContainsKey(m)) continue;
            indexes[m] = Load(env, m, outRoot);
        }
        // Name -> def (first one wins, like the game for a duplicate Name)
        var byName = new Dictionary<string, DefInfo>(StringComparer.Ordinal);
        foreach (var d in indexes.Values.SelectMany(i => i.Defs)) if (d.Name != "" && !byName.ContainsKey(d.Name)) byName[d.Name] = d;

        var hits = new List<(ModMeta m, int defs, string why)>();
        foreach (var (m, idx) in indexes)
        {
            if (m.Official || m == p || loadedRoots.Contains(m.Root)) continue;
            if (m.Deps.Any(dep => GameEnv.NormId(dep) == GameEnv.NormId(p.PackageId))) continue;   // C requires P: C's own extraction sees it
            int n = 0; string why = "";
            foreach (var d in idx.Defs)
            {
                if (d.DefName == "") continue;   // abstract
                var toks = new HashSet<string>(d.Tokens, StringComparer.Ordinal) { d.DefName };
                if (d.Name != "") toks.Add(d.Name);
                var cur = d; int guard = 0;
                while (cur.Parent != "" && byName.TryGetValue(cur.Parent, out var par) && guard++ < 30)
                {
                    toks.UnionWith(par.Tokens); if (par.Name != "") toks.Add(par.Name);
                    cur = par;
                }
                if (parsed.Any(xp => (xp.Type == "*" || xp.Type == d.Type)
                        && (xp.DefNames.Length == 0 || xp.DefNames.Contains(d.DefName))
                        && xp.Groups.All(gr => gr.all ? gr.lits.All(toks.Contains) : gr.lits.Any(toks.Contains))))
                { n++; if (why == "") why = "xpath : " + d.DefName; }
            }
            // defs inheriting a Name defined nowhere (put on a def by a patch: Name="BiosculpterPodBase" on the vanilla pod),
            // in a mod that patches a def P patches by defName: they most likely inherit from that def
            if (n == 0 && idx.Refs.Overlaps(pDefNames) && idx.Defs.Any(d => d.DefName != "" && d.Parent != "" && !byName.ContainsKey(d.Parent)))
            { n = 1; why = "patche aussi " + string.Join(", ", idx.Refs.Intersect(pDefNames).Take(3)); }
            if (n > 0) hits.Add((m, n, why));
        }
        if (hits.Count > Max)
            rep.Warn($"Mods actifs touchés par les patchs : {hits.Count}, seuls les {Max} plus touchés sont chargés (xpath trop général ?)");
        foreach (var h in hits.OrderByDescending(h => h.defs).Take(Max))
        {
            res.Add(h.m);
            rep.Notes.Add($"  touché : {h.m.Name} [{h.m.PackageId}] ({h.defs} def(s), {h.why})");
        }
        Console.WriteLine($"Mods actifs touchés par les patchs : {res.Count}  (index {indexes.Count} mods, {sw.Elapsed.TotalSeconds:F1}s)");
        return res;
    }

    static List<string> XPathsOf(GameEnv env, ModMeta m)
    {
        var res = new List<string>();
        foreach (var f in FoldersAll(env, m))
        {
            var dir = Path.Combine(f, "Patches");
            if (!Directory.Exists(dir)) continue;
            foreach (var file in Directory.EnumerateFiles(dir, "*.xml", SearchOption.AllDirectories))
            {
                var d = new XmlDocument();
                try { d.Load(file); } catch { continue; }
                foreach (XmlNode x in d.SelectNodes("//xpath")!) { var t = x.InnerText.Trim(); if (t != "") res.Add(t); }
            }
        }
        return res;
    }

    /// <summary>Load folders of a mod with every condition assumed (m.Folders left as it was).</summary>
    static List<string> FoldersAll(GameEnv env, ModMeta m)
    {
        var saved = (m.Folders.ToList(), m.ConditionalFolders.ToList());
        var savedAll = GameEnv.AssumeAll; GameEnv.AssumeAll = true;
        try { env.ComputeFolders(m, new HashSet<string>()); return m.Folders.ToList(); }
        finally
        {
            GameEnv.AssumeAll = savedAll;
            m.Folders.Clear(); m.Folders.AddRange(saved.Item1);
            m.ConditionalFolders.Clear(); m.ConditionalFolders.UnionWith(saved.Item2);
        }
    }

    static ModIndex Load(GameEnv env, ModMeta m, string outRoot)
    {
        var dir = Path.Combine(outRoot, "_cache", "defindex");
        var file = Path.Combine(dir, Safe(m.Official ? "official_" + m.PackageId : m.PackageId) + ".tsv");
        string stamp;
        try
        {
            long t = Directory.GetLastWriteTimeUtc(m.Root).Ticks;
            foreach (var d in Directory.EnumerateDirectories(m.Root, "*", SearchOption.AllDirectories))
                t = Math.Max(t, Directory.GetLastWriteTimeUtc(d).Ticks);
            stamp = $"v4|{env.Version}|{m.Root}|{t}";
        }
        catch { return new ModIndex(); }
        // several extractors may run at once (New-Inventaire.ps1 measures 4 mods in parallel): a cache file being
        // written by another process is rebuilt in memory, and the cache is written to a temporary file then moved
        if (File.Exists(file))
        {
            try
            {
                var lines = File.ReadAllLines(file);
                if (lines.Length > 0 && lines[0] == stamp) return Parse(lines, m.PackageId);
            }
            catch (Exception ex) when (ex is IOException or UnauthorizedAccessException) { }
        }
        var idx = Build(env, m);
        var sb = new StringBuilder(); sb.AppendLine(stamp);
        foreach (var r in idx.Refs) sb.Append("R\t").AppendLine(r);
        foreach (var d in idx.Defs) sb.Append("D\t").Append(d.Type).Append('\t').Append(d.DefName).Append('\t').Append(d.Name).Append('\t').Append(d.Parent).Append('\t').AppendLine(string.Join(" ", d.Tokens));
        try
        {
            Directory.CreateDirectory(dir);
            var tmp = file + "." + Environment.ProcessId + ".tmp";
            File.WriteAllText(tmp, sb.ToString(), new UTF8Encoding(false));
            // several extractions in parallel can replace the same cache file at once: File.Move then throws
            // UnauthorizedAccessException, not only IOException (crash seen on 06/12/2026, 3 extractions at once)
            try { File.Move(tmp, file, true); } catch (Exception ex) when (ex is IOException or UnauthorizedAccessException) { try { File.Delete(tmp); } catch (Exception) { } }
        }
        catch (Exception ex) when (ex is IOException or UnauthorizedAccessException) { }
        return idx;
    }

    static ModIndex Parse(string[] lines, string mod)
    {
        var idx = new ModIndex();
        foreach (var l in lines.Skip(1))
        {
            var p = l.Split('\t');
            if (p[0] == "R" && p.Length > 1) idx.Refs.Add(p[1]);
            else if (p[0] == "D" && p.Length > 5)
                idx.Defs.Add(new DefInfo { Mod = mod, Type = p[1], DefName = p[2], Name = p[3], Parent = p[4], Tokens = p[5].Split(' ', StringSplitOptions.RemoveEmptyEntries) });
        }
        return idx;
    }

    static string Safe(string s) => string.Concat(s.Select(c => Path.GetInvalidFileNameChars().Contains(c) ? '_' : c));

    static ModIndex Build(GameEnv env, ModMeta m)
    {
        var idx = new ModIndex();
        foreach (var f in FoldersAll(env, m))
            foreach (var sub in new[] { "Defs", "Patches" })
            {
                var dir = Path.Combine(f, sub);
                if (!Directory.Exists(dir)) continue;
                foreach (var file in Directory.EnumerateFiles(dir, "*.xml", SearchOption.AllDirectories))
                {
                    var d = new XmlDocument();
                    try { d.Load(file); } catch { continue; }
                    if (sub == "Patches")
                        // only xpaths that give a def a Name (PatchOperationAttributeAdd/Set "Name"): the mod builds defs on it
                        foreach (XmlNode x in d.SelectNodes("//xpath")!)
                            if (x.ParentNode is XmlElement op && op.GetAttribute("Class").Contains("Attribute", StringComparison.Ordinal)
                                && op["attribute"]?.InnerText.Trim() == "Name")
                                foreach (Match mm in DefNameLit.Matches(x.InnerText)) idx.Refs.Add(mm.Groups[1].Value);
                    // defs: top-level children of <Defs>, and defs inside patch values (added by PatchOperationAdd)
                    var nodes = sub == "Defs" ? d.DocumentElement?.ChildNodes.OfType<XmlElement>() : d.SelectNodes("//value/*")!.OfType<XmlElement>();
                    foreach (var e in nodes ?? Enumerable.Empty<XmlElement>())
                    {
                        var dn = e["defName"]?.InnerText.Trim() ?? "";
                        var name = e.GetAttribute("Name");
                        if (dn == "" && name == "") continue;
                        if (e.GetAttribute("Abstract").Equals("True", StringComparison.OrdinalIgnoreCase)) dn = "";
                        var toks = new HashSet<string>(StringComparer.Ordinal);
                        foreach (XmlElement c in e.SelectNodes(".//*")!)
                        {
                            var cls = c.GetAttribute("Class"); if (cls != "") toks.Add(cls);
                            if (c.Name.EndsWith("Class", StringComparison.Ordinal) && c.ChildNodes.Count == 1 && c.FirstChild is XmlText)
                            { var v = c.InnerText.Trim(); if (v.Length is > 0 and < 120 && !v.Contains(' ')) toks.Add(v); }
                        }
                        idx.Defs.Add(new DefInfo { Mod = m.PackageId, Type = e.Name, DefName = dn, Name = name, Parent = e.GetAttribute("ParentName"), Tokens = toks.ToArray() });
                    }
                }
            }
        return idx;
    }
}
