
package com.example.econav_ai

import android.os.Handler
import android.os.Looper
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.FileOutputStream

class MainActivity : FlutterActivity() {

    private val CHANNEL = "econav_ai/offline_database"

    companion object {
        private const val DATABASE_NAME = "kerala_routing_android.db"
        private const val EXPECTED_SIZE = 522964992L
    }

    override fun configureFlutterEngine(
        flutterEngine: FlutterEngine
    ) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            CHANNEL
        ).setMethodCallHandler { call, result ->

            if (call.method == "extractRoutingDatabase") {

                Thread {
                    try {
                        val targetFile = File(filesDir, DATABASE_NAME)
                        val tempFile = File(filesDir, "$DATABASE_NAME.tmp")

                        // Reuse only a complete database file.
                        if (!targetFile.exists() ||
                            targetFile.length() != EXPECTED_SIZE) {

                            targetFile.delete()
                            tempFile.delete()

                            assets.open(
                                "flutter_assets/assets/offline/database/$DATABASE_NAME"
                            ).use { input ->

                                FileOutputStream(tempFile).use { output ->
                                    val buffer = ByteArray(1024 * 1024)

                                    while (true) {
                                        val bytesRead = input.read(buffer)
                                        if (bytesRead == -1) break

                                        output.write(buffer, 0, bytesRead)
                                    }

                                    output.fd.sync()
                                }
                            }

                            if (tempFile.length() != EXPECTED_SIZE) {
                                throw Exception(
                                    "Extracted database size is incorrect: ${tempFile.length()}"
                                )
                            }

                            if (!tempFile.renameTo(targetFile)) {
                                throw Exception(
                                    "Could not finalize routing database copy."
                                )
                            }
                        }

                        if (targetFile.length() != EXPECTED_SIZE) {
                            throw Exception(
                                "Routing database verification failed."
                            )
                        }

                        Handler(Looper.getMainLooper()).post {
                            result.success(
                                mapOf(
                                    "path" to targetFile.absolutePath,
                                    "size" to targetFile.length()
                                )
                            )
                        }

                    } catch (e: Exception) {
                        Handler(Looper.getMainLooper()).post {
                            result.error(
                                "DATABASE_EXTRACTION_FAILED",
                                e.message,
                                null
                            )
                        }
                    }
                }.start()

            } else {
                result.notImplemented()
            }
        }
    }
}
