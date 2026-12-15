import java.io.FileInputStream
import java.util.Properties

plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Chave de assinatura própria, guardada fora do repositório. O key.properties
// fica em ~/.chaves/ficha-symbaroum/ ou no caminho da variável de ambiente
// FICHA_SYMBAROUM_KEY_PROPERTIES. Sem ele, o release usa a chave de depuração.
val arquivoDaChave = file(
    System.getenv("FICHA_SYMBAROUM_KEY_PROPERTIES")
        ?: "${System.getProperty("user.home")}/.chaves/ficha-symbaroum/key.properties",
)
val propriedadesDaChave = Properties().apply {
    if (arquivoDaChave.exists()) FileInputStream(arquivoDaChave).use { load(it) }
}
val temChavePropria = arquivoDaChave.exists()

android {
    namespace = "com.example.flutter_app_symba"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_11.toString()
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "com.example.flutter_app_symba"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        if (temChavePropria) {
            create("release") {
                // storeFile relativo é lido a partir da pasta do key.properties.
                storeFile = arquivoDaChave.parentFile.resolve(propriedadesDaChave["storeFile"] as String)
                storePassword = propriedadesDaChave["storePassword"] as String
                keyAlias = propriedadesDaChave["keyAlias"] as String
                keyPassword = propriedadesDaChave["keyPassword"] as String
            }
        }
    }

    buildTypes {
        release {
            signingConfig = if (temChavePropria) {
                signingConfigs.getByName("release")
            } else {
                logger.warn("Chave própria não encontrada em $arquivoDaChave: o release será assinado com a chave de depuração.")
                signingConfigs.getByName("debug")
            }
        }
    }
}

flutter {
    source = "../.."
}
