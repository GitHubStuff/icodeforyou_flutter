// programs/{{name.snakeCase()}}/android/app/src/main/kotlin/{{org_name.pathCase()}}/{{name.snakeCase()}}/MainActivity.kt
package {{{org_name}}}.{{name.snakeCase()}}

import android.os.Bundle
import android.view.WindowInsets
import io.flutter.embedding.android.FlutterActivity

class MainActivity : FlutterActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        // Keep the status bar hidden until Dart takes control of it.
        window.insetsController?.hide(WindowInsets.Type.statusBars())
    }
}