package li.songe.gkd.root

import android.content.Intent
import android.database.sqlite.SQLiteDatabase
import java.io.File

internal const val MAX_LAUNCHER_ROWS = 10_000

internal fun collectDetectorFolderPackages(
    reads: List<List<LauncherFolderEntry>?>,
): Array<String>? {
    if (reads.isEmpty()) return null
    val packages = hashSetOf<String>()
    for (entries in reads) {
        if (entries == null || entries.size > MAX_LAUNCHER_ROWS) return null
        packages.addAll(findDetectorFolderPackages(entries))
    }
    return packages.sorted().toTypedArray()
}

/** Root process only. Read the launcher database; do not change launcher data. */
internal fun readDetectorFolderPackages(): Array<String>? {
    val directories = listOf(
        // RootService inherits app data isolation. The FBE mirror is a real mount path
        // and survives SQLite canonicalization without changing any mount or HMA setting.
        File("/data_mirror/data_de/null/0/com.miui.home/databases"),
        File("/data_mirror/data_ce/null/0/com.miui.home/databases"),
        File("/data/user_de/0/com.miui.home/databases"),
        File("/data/user/0/com.miui.home/databases"),
    )
    val reads = directories.flatMap { it.listFiles().orEmpty().toList() }
        .filter { it.name.matches(Regex("launcher[0-9]+x[0-9]+\\.db")) }
        .map { file ->
            runCatching {
                SQLiteDatabase.openDatabase(file.path, null,
                    SQLiteDatabase.OPEN_READONLY or SQLiteDatabase.NO_LOCALIZED_COLLATORS).use { db ->
                    val entries = arrayListOf<LauncherFolderEntry>()
                    // Read one extra row so a truncated result never masquerades as a complete scan.
                    db.rawQuery(
                        "SELECT _id, container, intent FROM favorites LIMIT ${MAX_LAUNCHER_ROWS + 1}",
                        null,
                    ).use { cursor ->
                        while (cursor.moveToNext()) {
                            val intent = cursor.getString(2)
                            val packageName = intent?.let {
                                runCatching { Intent.parseUri(it, 0).component?.packageName }.getOrNull()
                            }
                            entries.add(LauncherFolderEntry(cursor.getLong(0), cursor.getLong(1), packageName))
                        }
                    }
                    entries
                }
            }.onFailure { android.util.Log.w("GKD-Folder", "Launcher whitelist read failed: ${file.path}", it) }
                .getOrNull()
        }
    return collectDetectorFolderPackages(reads)
}
