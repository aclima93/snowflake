import org.jetbrains.kotlin.gradle.dsl.JvmTarget
import org.jetbrains.kotlin.gradle.swiftexport.ExperimentalSwiftExportDsl

plugins {
    alias(libs.plugins.kotlin.multiplatform)
    alias(libs.plugins.android.kotlin.multiplatform.library)
    alias(libs.plugins.kotlin.serialization)
    alias(libs.plugins.ksp)
    alias(libs.plugins.room)
    alias(libs.plugins.ktlint)
}

kotlin {
    android {
        namespace = "io.bloco.snowflake.shared"
        compileSdk {
            version = release(37) {
                minorApiLevel = 1
            }
        }
        minSdk = 26

        compilerOptions {
            jvmTarget.set(JvmTarget.JVM_25)
        }

        // Runs commonTest on the JVM
        withHostTest {}
    }

    iosArm64()
    iosSimulatorArm64()
    // No macOS app yet. This target catches iOS-only code in the shared module.
    macosArm64()

    compilerOptions {
        freeCompilerArgs.addAll(
            "-opt-in=kotlin.experimental.ExperimentalObjCRefinement",
            "-opt-in=kotlinx.coroutines.ExperimentalCoroutinesApi",
            // Room needs an expect object for its generated database code
            "-Xexpect-actual-classes",
        )
    }

    export {
        @OptIn(ExperimentalSwiftExportDsl::class)
        swift {
            moduleName = "Shared"
            rootPackage = "io.bloco.snowflake"
            // Registers embedSwiftExportForXcode, which Xcode runs on every build
            xcodeIntegration {}
        }
    }

    sourceSets {
        commonMain.dependencies {
            implementation(libs.kotlinx.coroutines.core)
            implementation(libs.kotlinx.datetime)
            implementation(libs.kotlinx.immutable)
            implementation(project.dependencies.platform(libs.androidx.compose.bom))
            implementation(libs.androidx.compose.runtime.annotation)
            implementation(libs.androidx.datastore.core)
            implementation(libs.androidx.lifecycle.viewmodel)
            implementation(libs.ktor.client.core)
            implementation(libs.ktor.json)
            implementation(libs.room.runtime)
        }
        androidMain.dependencies {
            implementation(libs.timber)
        }
        appleMain.dependencies {
            implementation(libs.ktor.client.darwin)
            implementation(libs.ktor.content.negociation)
            implementation(libs.sqlite.bundled)
        }
        commonTest.dependencies {
            implementation(libs.kotlin.test)
            implementation(libs.kotlinx.coroutines.test)
            implementation(libs.ktor.client.mock)
            implementation(libs.ktor.content.negociation)
        }
    }
}

room {
    schemaDirectory("$projectDir/schemas")
}

dependencies {
    listOf("kspAndroid", "kspIosArm64", "kspIosSimulatorArm64", "kspMacosArm64").forEach {
        add(it, libs.room.compiler)
    }
}

ktlint {
    filter {
        exclude { it.file.path.contains("/build/generated/") }
    }
}
