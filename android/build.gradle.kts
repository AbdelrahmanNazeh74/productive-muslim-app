plugins {
    id("com.google.gms.google-services") version "4.4.2" apply false
    id("com.google.firebase.crashlytics") version "3.0.2" apply false
}

allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

val newBuildDir: Directory =
    rootProject.layout.buildDirectory
        .dir("../../build")
        .get()
rootProject.layout.buildDirectory.value(newBuildDir)

subprojects {
    val newSubprojectBuildDir: Directory = newBuildDir.dir(project.name)
    project.layout.buildDirectory.value(newSubprojectBuildDir)
}
subprojects {
    project.evaluationDependsOn(":app")
}

// Plugins that still compile against an old Android version (geocoding uses 33)
// are raised to the app's own, which their newer AndroidX libraries ask for.
subprojects {
    plugins.withId("com.android.library") {
        extensions.configure<com.android.build.api.variant.LibraryAndroidComponentsExtension> {
            finalizeDsl { library ->
                if ((library.compileSdk ?: 0) < 36) library.compileSdk = 36
            }
        }
    }
}

// AGP 8.0+ requires an explicit `namespace` in every Android library module.
// Older pub packages (e.g. isar_flutter_libs 3.1.0+1) still rely on the
// `package` attribute in AndroidManifest.xml which is no longer accepted.
// We set the namespace at plugin-apply time (inside plugins.withId), which
// fires BEFORE AGP reads the namespace during its own afterEvaluate —
// "during evaluation", not after, which is what AGP requires.
subprojects {
    plugins.withId("com.android.library") {
        val lib = extensions.findByType(com.android.build.gradle.LibraryExtension::class.java)
        if (lib != null && lib.namespace == null) {
            val mf = file("src/main/AndroidManifest.xml")
            if (mf.exists()) {
                Regex("""package\s*=\s*"([^"]+)"""")
                    .find(mf.readText())?.groupValues?.get(1)
                    ?.let { lib.namespace = it }
            }
        }
    }
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
