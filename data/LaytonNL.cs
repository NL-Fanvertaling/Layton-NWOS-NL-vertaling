using System;
using System.Collections.Generic;
using System.IO;
using System.IO.Compression;
using System.Security.Cryptography;
using System.Text;

public static class LaytonNL
{
    static string Sha(byte[] b)
    {
        using (var s = SHA256.Create())
            return BitConverter.ToString(s.ComputeHash(b)).Replace("-", "").ToLowerInvariant();
    }

    // Maakt een doelbestand uit het originele spelbestand + (optioneel) een patch met de verschillen.
    // Geeft "" terug als het gelukt is, anders een foutmelding.
    public static string Maak(string bron, string bronSha, int lengte, string patch, string doelSha, string doel)
    {
        byte[] src = File.ReadAllBytes(bron);
        if (Sha(src) != bronSha) return "origineel bestand is anders dan verwacht";
        byte[] t = new byte[lengte];
        Array.Copy(src, t, Math.Min(src.Length, lengte));
        if (!string.IsNullOrEmpty(patch))
        {
            byte[] p;
            using (var fs = File.OpenRead(patch))
            using (var g = new GZipStream(fs, CompressionMode.Decompress))
            using (var ms = new MemoryStream()) { g.CopyTo(ms); p = ms.ToArray(); }
            int n = BitConverter.ToInt32(p, 0), q = 4;
            for (int i = 0; i < n; i++)
            {
                int o = BitConverter.ToInt32(p, q), l = BitConverter.ToInt32(p, q + 4);
                q += 8;
                Buffer.BlockCopy(p, q, t, o, l);
                q += l;
            }
        }
        if (Sha(t) != doelSha) return "resultaat klopt niet";
        Directory.CreateDirectory(Path.GetDirectoryName(doel));
        File.WriteAllBytes(doel, t);
        return "";
    }

    static string RStr(byte[] b, ref int p)
    {
        int n = BitConverter.ToInt32(b, p); p += 4;
        if (n == 0) return "";
        if (n < 0) { string s = Encoding.Unicode.GetString(b, p, -2 * n - 2); p += -2 * n; return s; }
        string r = Encoding.GetEncoding(28591).GetString(b, p, n - 1); p += n; return r;
    }

    static void W(Stream o, int v) { o.Write(BitConverter.GetBytes(v), 0, 4); }

    static void WStr(Stream o, string s)
    {
        if (s.Length == 0) { W(o, 0); return; }
        bool ascii = true;
        foreach (char c in s) if (c >= 0x80) { ascii = false; break; }
        if (ascii)
        {
            byte[] e = Encoding.ASCII.GetBytes(s);
            W(o, e.Length + 1); o.Write(e, 0, e.Length); o.WriteByte(0);
        }
        else
        {
            byte[] e = Encoding.Unicode.GetBytes(s);
            W(o, -(e.Length / 2 + 1)); o.Write(e, 0, e.Length); o.WriteByte(0); o.WriteByte(0);
        }
    }

    // Zet de Nederlandse teksten in het Duitse taalvak (kolom 5) van DA_TextMaster.
    public static int TextMaster(string uexpIn, string uassetIn, string uexpUit, string uassetUit,
                                 Dictionary<long, string> tr)
    {
        byte[] b = File.ReadAllBytes(uexpIn);
        byte[] a = File.ReadAllBytes(uassetIn);
        var o = new MemoryStream();
        o.Write(b, 0, 6);
        uint cnt = BitConverter.ToUInt32(b, 2);
        int p = 6, gedaan = 0;
        for (uint i = 0; i < cnt; i++)
        {
            o.Write(b, p, 10);
            long id = BitConverter.ToUInt32(b, p + 2);
            p += 10;
            var ss = new string[10];
            for (int k = 0; k < 10; k++) ss[k] = RStr(b, ref p);
            string nl;
            if (tr.TryGetValue(id, out nl)) { ss[5] = nl; gedaan++; } else ss[5] = ss[2];
            if (id == 2079) for (int k = 0; k < 10; k++) ss[k] = "Nederlands";
            foreach (var s in ss) WStr(o, s);
        }
        o.Write(b, p, b.Length - p);
        byte[] ob = o.ToArray();
        if (BitConverter.ToInt64(a, 651) != a.Length) throw new Exception("Onbekende versie van DA_TextMaster.uasset");
        Array.Copy(BitConverter.GetBytes((long)(ob.Length - 4)), 0, a, 643, 8);
        Array.Copy(BitConverter.GetBytes((long)(a.Length + ob.Length - 4)), 0, a, 251, 8);
        File.WriteAllBytes(uexpUit, ob);
        File.WriteAllBytes(uassetUit, a);
        return gedaan;
    }
}
