allprojects {
    repositories {
        google()
        mavenCentral()
        // --- Unity export wiring (see mobile_app/README.md "Linking a Unity export" section) ---
        // Once you have exported a Unity project into android/unityLibrary, uncomment the
        // flatDir block below so Gradle can find the AARs/libs it contains.
        // flatDir {
        //     dirs(file("${project(":unityLibrary").projectDir}/libs"))
        // }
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

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
