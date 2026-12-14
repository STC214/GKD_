rootProject.name = "gkd"
include(
    ":app",
    ":hidden_api",
    ":selector",
)
project(":app").projectDir = file("../app")
project(":hidden_api").projectDir = file("../hidden_api")
project(":selector").projectDir = file("../selector")

pluginManagement {
    repositories {
        mavenLocal()
        mavenCentral()
        google {
            content {
                includeGroupByRegex("com\\.android.*")
                includeGroupByRegex("com\\.google.*")
                includeGroupByRegex("androidx.*")
            }
        }
        maven("https://jitpack.io")
        gradlePluginPortal()
    }
}

dependencyResolutionManagement {
    versionCatalogs {
        create("libs") { from(files("libs.versions.toml")) }
    }
    repositories {
        mavenLocal()
        mavenCentral()
        google {
            content {
                includeGroupByRegex("com\\.android.*")
                includeGroupByRegex("com\\.google.*")
                includeGroupByRegex("androidx.*")
            }
        }
        maven("https://jitpack.io")
    }
}
