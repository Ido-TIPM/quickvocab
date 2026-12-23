// Keep the keystroke path free of PowerShell pipeline and regex work per entry.
// Windows PowerShell 5.1 ships the C# compiler used by Add-Type.
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text.RegularExpressions;

public sealed class ConceptSearch
{
    static readonly Regex Separator = new Regex(@"[^\p{L}\p{Nd}]+");
    static readonly Regex Punctuation = new Regex(@"[^\p{L}\p{Nd}+*]");
    static readonly HashSet<string> Stop = new HashSet<string>((
        "what that this with when word term called does have from thing make like your about which where there their").Split(' '));
    static readonly HashSet<string> Short = new HashSet<string>((
        "hit lag aim map api hud fps bar bot mob npc sql url css dom ram vfx sfx dpi hdr rgb gpu cpu art ink key tap pad " +
        "ui hp mp xp aoe ttk dot dps run rig web bug app").Split(' '));

    static string Norm(string text) { return Punctuation.Replace(text.ToLowerInvariant(), ""); }
    static string Phrase(string text) { return Separator.Replace(text.ToLowerInvariant(), " ").Trim(); }

    static string Stem(string word)
    {
        if (word.Length < 4) return word;
        if (word.Length > 4 && word.EndsWith("ies", StringComparison.Ordinal)) return word.Substring(0, word.Length-3)+"y";
        if (word.EndsWith("sses", StringComparison.Ordinal)) return word.Substring(0, word.Length-2);
        if (word.EndsWith("s", StringComparison.Ordinal) && !word.EndsWith("ss", StringComparison.Ordinal) &&
            !word.EndsWith("us", StringComparison.Ordinal) && !word.EndsWith("is", StringComparison.Ordinal))
            return word.Substring(0, word.Length-1);
        return word;
    }

    static HashSet<string> Words(string phrase)
    {
        return new HashSet<string>(phrase.Split(' ').Where(w => (w.Length >= 4 || Short.Contains(w)) && !Stop.Contains(w)).Select(Stem));
    }

    sealed class Entry
    {
        public string Summary, Area;
        public string[] Names, Phrases;
        public HashSet<string> Tokens;

        public int Score(string query, string phrase, HashSet<string> tokens)
        {
            if (Names[0] == query) return 5000;
            int value = 0;
            foreach (string name in Names)
            {
                if (name == query) return 4000;
                if (name.StartsWith(query, StringComparison.Ordinal)) value = 3000;
                else if (value == 0 && name.Contains(query)) value = 2000;
            }
            if (value == 0 && (Summary.Contains(query) || Area.Contains(query))) value = 1000;
            foreach (string token in tokens) if (Tokens.Contains(token)) value++;
            foreach (string name in Phrases) if (phrase.Contains(name)) return value+4;
            return value;
        }
    }

    readonly List<Entry> entries = new List<Entry>();

    public void Add(string term, string[] aliases, string area, string what, string say)
    {
        string[] names = new [] {term}.Concat(aliases ?? new string[0]).ToArray();
        entries.Add(new Entry {
            Summary = Norm(what), Area = area.ToLowerInvariant(), Names = names.Select(Norm).ToArray(),
            Phrases = names.Select(Phrase).Where(p => p.Contains(" ")).Select(p => " "+p+" ").ToArray(),
            Tokens = Words(Phrase(string.Join(" ", names)+" "+what+" "+say))
        });
    }

    public int[] Find(string text)
    {
        string query = Norm(text);
        if (query.Length == 0) return new int[0];
        string phrase = " "+Phrase(text)+" ";
        HashSet<string> tokens = Words(phrase);
        // Stable sorting preserves the author's order within a tie.
        return entries.Select((e,i) => new {Index=i, Score=e.Score(query, phrase, tokens)})
            .Where(x => x.Score > 0).OrderByDescending(x => x.Score).Select(x => x.Index).ToArray();
    }
}
