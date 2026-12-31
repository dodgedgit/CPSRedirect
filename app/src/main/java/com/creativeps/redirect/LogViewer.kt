package com.creativeps.redirect

fun android.app.Activity.showLogs() {
    val all = Runtime.getRuntime()
        .exec(arrayOf("logcat", "-d", "-v", "raw", "-s", "Go:*"))
        .inputStream.bufferedReader().readText()
    val hit = Regex("panic:|fatal error:").findAll(all).lastOrNull()
    val log = if (hit != null) all.substring(hit.range.first).take(5000)
        else all.takeLast(5000)

    android.app.AlertDialog.Builder(this)
        .setTitle("Crash")
        .setMessage(log)
        .setPositiveButton("Copy") { _, _ ->
            val cb = getSystemService(android.content.ClipboardManager::class.java)
            cb.setPrimaryClip(android.content.ClipData.newPlainText("log", log))
        }
        .setNegativeButton("Close", null)
        .show()
}
