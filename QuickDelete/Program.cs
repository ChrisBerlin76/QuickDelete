using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Windows.Forms;
using Microsoft.VisualBasic.FileIO;
using SearchOption = System.IO.SearchOption; // for FileSystem.DeleteFile/DeleteDirectory with Recycle Bin

internal static class Program
{
    [STAThread]
    private static int Main(string[] args)
    {
        // Flags
        bool permanent = args.Any(a => a.Equals("--permanent", StringComparison.OrdinalIgnoreCase));
        bool silent = args.Any(a => a.Equals("--silent", StringComparison.OrdinalIgnoreCase));
        bool force = args.Any(a => a.Equals("--force", StringComparison.OrdinalIgnoreCase)); // ignore errors

        // Targets (all non-flag args)
        var targets = args.Where(a => !a.StartsWith("--")).ToList();

        if (targets.Count == 0)
        {
            if (!silent)
            {
                MessageBox.Show(
                    "QuickDelete\n\nUsage:\n  QuickDelete.exe [--permanent] [--silent] [--force] <path1> <path2> ...\n\n" +
                    "Default: send to Recycle Bin.\n--permanent: permanently delete (no Recycle Bin)\n--silent: no popups\n--force: suppress error popups; non-zero exit code on failures",
                    "QuickDelete",
                    MessageBoxButtons.OK,
                    MessageBoxIcon.Information);
            }
            return 0;
        }

        var successes = new List<string>();
        var failures = new List<(string path, string error)>();

        foreach (var raw in targets)
        {
            // Explorer usually passes one path (%1); drag-and-drop or manual can pass many.
            var path = raw.Trim().Trim('"');

            try
            {
                if (File.Exists(path))
                {
                    DeleteFile(path, permanent);
                    successes.Add(path);
                }
                else if (Directory.Exists(path))
                {
                    DeleteDirectory(path, permanent);
                    successes.Add(path);
                }
                else
                {
                    throw new FileNotFoundException("Path not found", path);
                }
            }
            catch (Exception ex)
            {
                failures.Add((path, ex.Message));
                if (!silent && !force)
                {
                    MessageBox.Show(
                        $"Failed to delete:\n{path}\n\n{ex.Message}",
                        "QuickDelete – Error",
                        MessageBoxButtons.OK,
                        MessageBoxIcon.Error);
                }
            }
        }

        if (!silent)
        {
            if (failures.Count == 0)
            {
                MessageBox.Show(
                    $"{successes.Count} item(s) {(permanent ? "permanently deleted" : "sent to Recycle Bin")}.",
                    "QuickDelete",
                    MessageBoxButtons.OK,
                    MessageBoxIcon.Information);
            }
            else
            {
                var summary =
                    $"{successes.Count} succeeded, {failures.Count} failed.\n\nFirst error:\n{failures[0].path}\n{failures[0].error}";
                MessageBox.Show(summary, "QuickDelete – Completed with errors",
                    MessageBoxButtons.OK, MessageBoxIcon.Warning);
            }
        }

        // Exit code 0 = all good; 1 = some failure
        return failures.Count == 0 ? 0 : 1;
    }

    private static void DeleteFile(string path, bool permanent)
    {
        if (permanent)
        {
            // Permanent (best-effort: remove ReadOnly first)
            ClearAttributes(path);
            File.Delete(path);
        }
        else
        {
            // Send to Recycle Bin (no UI, no confirmation)
            FileSystem.DeleteFile(
                path,
                UIOption.OnlyErrorDialogs,
                RecycleOption.SendToRecycleBin,
                UICancelOption.DoNothing);
        }
    }

    private static void DeleteDirectory(string path, bool permanent)
    {
        if (permanent)
        {
            // Permanent recursive delete; clear attributes
            ClearAttributesRecursively(path);
            Directory.Delete(path, recursive: true);
        }
        else
        {
            FileSystem.DeleteDirectory(
                path,
                UIOption.OnlyErrorDialogs,
                RecycleOption.SendToRecycleBin);
        }
    }

    private static void ClearAttributes(string path)
    {
        try
        {
            var attrs = File.GetAttributes(path);
            if ((attrs & FileAttributes.ReadOnly) != 0 || (attrs & FileAttributes.System) != 0)
            {
                File.SetAttributes(path, attrs & ~(FileAttributes.ReadOnly | FileAttributes.System));
            }
        }
        catch { /* ignore */ }
    }

    private static void ClearAttributesRecursively(string dir)
    {
        try
        {
            foreach (var file in Directory.EnumerateFiles(dir, "*", SearchOption.AllDirectories))
            {
                ClearAttributes(file);
            }
            foreach (var sub in Directory.EnumerateDirectories(dir, "*", SearchOption.AllDirectories))
            {
                try
                {
                    var attrs = File.GetAttributes(sub);
                    if ((attrs & FileAttributes.ReadOnly) != 0 || (attrs & FileAttributes.System) != 0)
                    {
                        File.SetAttributes(sub, attrs & ~(FileAttributes.ReadOnly | FileAttributes.System));
                    }
                }
                catch { /* ignore */ }
            }
        }
        catch { /* ignore */ }
    }
}
