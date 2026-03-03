// Root-level build.gradle.kts

buildscript {
    repositories {
        google()
        mavenCentral()
    }
    dependencies {
        // ✅ Firebase Google Services plugin
        classpath("com.google.gms:google-services:4.3.15")
    }
}

allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

// Optional: Customize the build output directory outside the project folder
val customBuildDir = rootProject.layout.buildDirectory.dir("../../build").get()
rootProject.layout.buildDirectory.set(customBuildDir)

subprojects {
    val subprojectBuildDir = customBuildDir.dir(project.name)
    project.layout.buildDirectory.set(subprojectBuildDir)

    // Ensure the ':app' project is evaluated first, if necessary
    project.evaluationDependsOn(":app")
}

// Clean task to delete custom build directory
tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
