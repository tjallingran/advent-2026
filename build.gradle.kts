plugins {
    kotlin("jvm") version "2.3.21"
    application
}

repositories {
    mavenCentral()
}

// Run a single day from the command line:  ./gradlew -q run -Pday=3   (or: ./advent.sh run 3)
application {
    val day = providers.gradleProperty("day").orNull?.toInt()?.let { "%02d".format(it) }
    mainClass = if (day != null) "day$day.Day${day}Kt" else "util.NoDayKt"
}
