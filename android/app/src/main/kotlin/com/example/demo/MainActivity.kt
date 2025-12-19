package td.dnpadmin

import androidx.annotation.NonNull
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

import com.vanstone.trans.api.SystemApi
import com.vanstone.trans.api.PrinterApi

class MainActivity : FlutterActivity() {

    private val CHANNEL = "printer"

    override fun configureFlutterEngine(@NonNull flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            CHANNEL
        ).setMethodCallHandler { call, result ->

            if (call.method == "printText") {
                val text = call.argument<String>("text") ?: ""

                Thread {

                    try {
                        val fileDir = applicationContext.filesDir.absolutePath + "/"

                        /** 
                         * 1) Init system
                         *   - ต้อง init ก่อนทุกครั้งถึงจะเรียก Printer API ได้
                         */
                        val init = SystemApi.SystemInit_Api(
                            0,
                            fileDir.toByteArray(),
                            applicationContext
                        )

                        if (init != 0) {
                            result.error("INIT_FAIL", "SystemInit failed", null)
                            return@Thread
                        }

                        /**
                         * 2) รอ printer พร้อม
                         *   - บางครั้ง service ยังไม่ bind ทำให้ PrnStatus null
                         */
                        var retry = 0
                        var status = -1

                        while (retry < 50) {
                            try {
                                status = PrinterApi.PrnStatus_Api()
                                if (status >= 0) break // พร้อมใช้งาน
                            } catch (_: Exception) {}

                            Thread.sleep(100)
                            retry++
                        }

                        if (status < 0) {
                            result.error("PRINTER_NOT_READY", "still null after wait", null)
                            return@Thread
                        }


                        /**
                         * 3) เคลียร์ buffer
                         *   - ถ้าไม่เคลียร์บางทีข้อความค้าง
                         */
                        PrinterApi.PrnClrBuff_Api()

                        /**
                         * 4) ตั้งค่า font
                         */
                        PrinterApi.PrnFontSet_Api(24, 24, 0)


                        /**
                         * 5) ป้องกัน buffer overflow
                         *    - รายการยาวต้องตัดเป็น block
                         */
                        val blockSize = 200

                        for (i in text.indices step blockSize) {
                            val end = minOf(i + blockSize, text.length)
                            val part = text.substring(i, end)

                            PrinterApi.PrnStr_Api(part)
                        }

                        /**
                         * 6) feed กระดาษเผื่อกันข้อความโดนตัดท้าย 
                          PrinterApi.PrnStr_Api("\n\n\n\n")
                         */
                       
                        PrinterApi.PrnStr_Api("\n".repeat(5))


                        /**
                         * 7) เริ่มปริ้น
                         */
                        val ret = PrinterApi.PrnStart_Api()

                        if (ret != 0) {
                            result.error("PRINT_FAIL", "code=$ret", null)
                            return@Thread
                        }


                        /**
                         * 8) รอจนปริ้นจบ
                         *     - ป้องกันปริ้นไม่ครบเพราะ thread จบก่อน
                         */
                        var waitCnt = 0

                        while (waitCnt < 60) { // ~12วินาที
                            val st = PrinterApi.PrnStatus_Api()

                            if (st == 0) break
                            Thread.sleep(200)

                            waitCnt++
                        }

                        result.success("PRINT_OK")


                    } catch (e: Exception) {
                        result.error("EXCEPTION", e.message, null)
                    }

                }.start()

            } else {
                result.notImplemented()
            }
        }
    }
}
