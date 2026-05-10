buildscript {
	repositories {
		google()
		mavenCentral()
	}

	dependencies {
	// 🔥 Add the Google Services plugin for Firebase
	classpath("com.google.gms:google-services:4.3.15")
	}
}

plugins {
    id("com.google.gms.google-services") version "4.3.15" apply false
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

    // 🔥 Apply the Google Services plugin to subprojects
	afterEvaluate {
		if (project.name == "app") {
		    project.plugins.apply("com.google.gms.google-services")
        }
	}
}

subprojects {
    project.evaluationDependsOn(":app")
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
