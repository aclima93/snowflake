package io.bloco.snowflake

import kotlinx.cinterop.ExperimentalForeignApi
import platform.Foundation.NSApplicationSupportDirectory
import platform.Foundation.NSFileManager
import platform.Foundation.NSURL
import platform.Foundation.NSUserDomainMask

internal fun defaultDataDirectory(): String {
    val parent = NSFileManager.defaultManager.URLsForDirectory(NSApplicationSupportDirectory, NSUserDomainMask).first() as NSURL
    return checkNotNull(parent.URLByAppendingPathComponent("Snowflake")?.path)
}

// iOS includes the folder in iCloud and computer backups, like Android does with the app's data
@OptIn(ExperimentalForeignApi::class)
internal fun createDataDirectory(path: String) {
    check(NSFileManager.defaultManager.createDirectoryAtPath(path, withIntermediateDirectories = true, attributes = null, error = null)) {
        "Could not create the data folder"
    }
}
