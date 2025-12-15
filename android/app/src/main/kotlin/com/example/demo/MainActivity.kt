package com.example.dnpadmin

import android.content.*
import android.os.IBinder
import android.util.Log
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

// --------- Mock / Stub classes แทน SDK -----------------
class AidlPrinter {
    fun clearPrintData() { Log.d("Printer", "clearPrintData called") }
    fun setTextSize(size: Float) { Log.d("Printer", "setTextSize: $size") }
    fun setAlignment(align: Int) { Log.d("Printer", "setAlignment: $align") }
    fun addText(text: String) { Log.d("Printer", "addText: $text") }
    fun print() { Log.d("Printer", "print called") }

    companion object {
        fun Stub(): AidlPrinter { return AidlPrinter() }
    }
}

object AidlDeviceServiceManager {
    fun getService(name: String): IBinder? { return null }
}
// --------------------------------------------------------

class MainActivity : FlutterActivity() {

    private val CHANNEL = "pos_printer_a99"
    private var printer: AidlPrinter? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        // สร้าง printer แบบ mock
        printer = AidlPrinter.Stub()

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            CHANNEL
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "printText" -> {
                    val text = call.argument<String>("text") ?: ""
                    try {
                        val success = printTextWithSdk(text)
                        result.success(success)
                    } catch (e: Exception) {
                        e.printStackTrace()
                        result.error("PRINT_ERROR", e.message, null)
                    }
                }
                else -> result.notImplemented()
            }
        }
    }

    private fun printTextWithSdk(text: String): Boolean {
        return try {
            printer?.apply {
                clearPrintData()
                setTextSize(24f)
                setAlignment(1)
                addText(text + "\n\n")
                print()
            }
            true
        } catch (e: Exception) {
            e.printStackTrace()
            false
        }
    }
}
