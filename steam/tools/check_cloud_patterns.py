#!/usr/bin/env python3
"""Steam kit, Part F1: do the Auto-Cloud rules of steam/steam_cloud.md catch the right files?

    python steam/tools/check_cloud_patterns.py <user-data folder>

<user-data folder> is a Deckbuilder-RPG folder (the real one is %APPDATA%\\Deckbuilder-RPG; a test run's own folder works too).
It only READS file names and sizes. It prints which files each rule would sync, which stay on the PC, and fails (exit 1) when a
file that must sync is missed, a file that must stay local is caught, or the total passes the quota.
"""
import fnmatch, os, sys

QUOTA_BYTES = 104857600
QUOTA_FILES = 1000
# (subdirectory under the user-data folder, pattern, recursive) - the rules of steam_cloud.md, in order
RULES = [("saves", "*.json", True), ("saves", "*.png", True), ("", "feats_account.json", False),
         ("", "daily_account.json", False), ("", "meta.cfg", False)]
MUST_STAY_LOCAL = ("logs/", "shader_cache/", "vulkan/", "build_cache/", "test_saves/", "settings.cfg", "boot_state.cfg")
MUST_STAY_LOCAL_ENDS = (".bak", ".bak2", ".bak3", ".tmp")


def rule_for(rel):
    folder, name = os.path.split(rel)
    for index, (sub, pattern, recursive) in enumerate(RULES):
        inside = folder == sub or (recursive and (folder + "/").startswith(sub + "/"))
        if inside and fnmatch.fnmatchcase(name.lower(), pattern.lower()):
            return index
    return -1


def main():
    if len(sys.argv) != 2 or not os.path.isdir(sys.argv[1]):
        print(__doc__)
        return 2
    root = sys.argv[1]
    synced, local, problems = [], [], []
    for folder, _dirs, files in os.walk(root):
        for name in files:
            path = os.path.join(folder, name)
            rel = os.path.relpath(path, root).replace("\\", "/")
            size = os.path.getsize(path)
            index = rule_for(rel)
            (synced if index >= 0 else local).append((rel, size, index))
            keep_local = rel.startswith(MUST_STAY_LOCAL) or rel.endswith(MUST_STAY_LOCAL_ENDS)
            if index >= 0 and keep_local:
                problems.append("synced but must stay local: " + rel)
            is_save = rel.startswith("saves/") and rel.endswith((".json", ".png"))
            if index < 0 and (is_save or rel in ("feats_account.json", "daily_account.json", "meta.cfg")):
                problems.append("must sync but no rule catches it: " + rel)
    total = sum(size for _rel, size, _i in synced)
    print("synced: %d files, %.2f MB (quota %d files, %.0f MB)" % (len(synced), total / 1048576, QUOTA_FILES, QUOTA_BYTES / 1048576))
    for rel, size, index in sorted(synced):
        print("  rule %d  %8d  %s" % (index + 1, size, rel))
    by_top = {}
    for rel, size, _i in local:
        top = rel.split("/")[0] + ("/" if "/" in rel else "")
        count, amount = by_top.get(top, (0, 0))
        by_top[top] = (count + 1, amount + size)
    print("stay on this PC: %d files" % len(local))
    for top in sorted(by_top):
        print("  %5d files %9.1f MB  %s" % (by_top[top][0], by_top[top][1] / 1048576, top))
    if len(synced) > QUOTA_FILES:
        problems.append("more files than the quota")
    if total > QUOTA_BYTES:
        problems.append("more bytes than the quota")
    for line in problems:
        print("PROBLEM: " + line)
    print("RESULT: " + ("FAIL" if problems else "PASS"))
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
