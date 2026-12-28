package io.bloco.snowflake.data.database

import timber.log.Timber
import java.io.File

fun AppDatabase.clear() {
    try {
        if (isOpen) close()
        openHelper.readableDatabase.path?.let { File(it).delete() }
    } catch (e: Exception) {
        Timber.e(e, "Failed to delete database")
    }
}
