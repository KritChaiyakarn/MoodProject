// android/build.gradle.kts

buildscript {
    repositories {
        google()
        mavenCentral()
    }
    dependencies {
        // ถ้าไม่ได้ใช้ Firebase แล้ว ไม่ต้องใส่ classpath ของ google-services ครับ
        // แต่ถ้าจะใช้ ให้เอาบรรทัดข้างล่างนี้กลับมา (เอา // ออก)
        // classpath("com.google.gms:google-services:4.4.2")
    }
}

allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

// --- ❌ ลบส่วน newBuildDir ออกไปให้หมดเลยครับ ❌ ---
// แล้วใส่แค่ 2 ส่วนนี้แทน (เป็นค่ามาตรฐานของ Flutter):

rootProject.buildDir = file("../build")

subprojects {
    project.buildDir = file("${rootProject.buildDir}/${project.name}")
}
subprojects {
    project.evaluationDependsOn(":app")
}

tasks.register<Delete>("clean") {
    delete(rootProject.buildDir)
}