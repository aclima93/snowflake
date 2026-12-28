package io.bloco.snowflake

import kotlinx.cinterop.ExperimentalForeignApi
import platform.Foundation.NSApplicationSupportDirectory
import platform.Foundation.NSFileManager
import platform.Foundation.NSURL
import platform.Foundation.NSURLIsExcludedFromBackupKey
import platform.Foundation.NSUserDomainMask

internal fun defaultDataDirectory(): String {
    val parent = NSFileManager.defaultManager.URLsForDirectory(NSApplicationSupportDirectory, NSUserDomainMask).first() as NSURL
    return checkNotNull(parent.URLByAppendingPathComponent("Snowflake")?.path)
}

// Everything in the folder stays on this device: iCloud and computer backups skip it
@OptIn(ExperimentalForeignApi::class)
internal fun createDataDirectory(path: String) {
    check(NSFileManager.defaultManager.createDirectoryAtPath(path, withIntermediateDirectories = true, attributes = null, error = null)) {
        "Could not create the data folder"
    }
    check(NSURL.fileURLWithPath(path).setResourceValue(true, forKey = NSURLIsExcludedFromBackupKey, error = null)) {
        "Could not exclude the data folder from backups"
    }
}
