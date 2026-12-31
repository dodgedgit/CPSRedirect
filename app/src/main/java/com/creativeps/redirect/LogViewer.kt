package com.creativeps.redirect

fun android.app.Activity.showLogs() {
    val log = Runtime.getRuntime()
        .exec(arrayOf("logcat", "-d", "-t", "400"))
        .inputStream.bufferedReader().readText()

    android.app.AlertDialog.Builder(this)
        .setTitle("Logs")
        .setMessage(log.takeLast(6000))
        .setPositiveButton("Copy") { _, _ ->
            val cb = getSystemService(android.content.ClipboardManager::class.java)
            cb.setPrimaryClip(android.content.ClipData.newPlainText("log", log.takeLast(30000)))
        }
        .setNegativeButton("Close", null)
        .show()
}
