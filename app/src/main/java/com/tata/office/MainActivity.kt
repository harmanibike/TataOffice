package com.tata.office

import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Description
import androidx.compose.material.icons.filled.GridOn
import androidx.compose.material.icons.filled.Slideshow
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp

class MainActivity : ComponentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        setContent {
            MaterialTheme {
                TataOfficeApp()
            }
        }
    }
}

private data class OfficeEditor(
    val title: String,
    val subtitle: String,
    val icon: ImageVector,
    val accent: Color
)

@Composable
private fun TataOfficeApp() {
    val editors = listOf(
        OfficeEditor("Tata Writer", "Dokumen dan tulisan", Icons.Default.Description, Color(0xFF2878D0)),
        OfficeEditor("Tata Sheets", "Tabel dan perhitungan", Icons.Default.GridOn, Color(0xFF16865A)),
        OfficeEditor("Tata Slides", "Presentasi", Icons.Default.Slideshow, Color(0xFFD87532))
    )
    var selectedEditor by remember { mutableStateOf<OfficeEditor?>(null) }

    Surface(
        modifier = Modifier.fillMaxSize(),
        color = Color(0xFFF5F7FA)
    ) {
        if (selectedEditor == null) {
            Column(
                modifier = Modifier.fillMaxSize().padding(22.dp),
                verticalArrangement = Arrangement.spacedBy(18.dp)
            ) {
                Text("Tata Office", fontSize = 30.sp, fontWeight = FontWeight.Bold, color = Color(0xFF172334))
                Text("Ruang kerja produktif Anda", fontSize = 14.sp, color = Color(0xFF687586))
                Spacer(modifier = Modifier.height(4.dp))
                editors.forEach { editor ->
                    EditorCard(editor = editor, onClick = { selectedEditor = editor })
                }
                Spacer(modifier = Modifier.height(8.dp))
                Text("Bekerja offline. File tetap tersimpan di perangkat Anda.", fontSize = 12.sp, color = Color(0xFF687586))
            }
        } else {
            Column(
                modifier = Modifier.fillMaxSize().padding(22.dp),
                verticalArrangement = Arrangement.spacedBy(16.dp)
            ) {
                Text("‹  Kembali", color = Color(0xFF2878D0), modifier = Modifier.clickable { selectedEditor = null })
                Text(selectedEditor!!.title, fontSize = 28.sp, fontWeight = FontWeight.Bold)
                Text(selectedEditor!!.subtitle, color = Color(0xFF687586))
                Box(
                    modifier = Modifier.fillMaxWidth().weight(1f).background(Color.White, RoundedCornerShape(18.dp)).padding(20.dp),
                    contentAlignment = Alignment.Center
                ) {
                    Text("Area editor akan dibangun pada tahap berikutnya.", color = Color(0xFF687586))
                }
            }
        }
    }
}

@Composable
private fun EditorCard(editor: OfficeEditor, onClick: () -> Unit) {
    Row(
        modifier = Modifier.fillMaxWidth()
            .background(Color.White, RoundedCornerShape(18.dp))
            .clickable(onClick = onClick)
            .padding(18.dp),
        verticalAlignment = Alignment.CenterVertically,
        horizontalArrangement = Arrangement.spacedBy(16.dp)
    ) {
        Box(
            modifier = Modifier.size(52.dp).background(editor.accent.copy(alpha = 0.12f), RoundedCornerShape(14.dp)),
            contentAlignment = Alignment.Center
        ) {
            androidx.compose.material3.Icon(
                imageVector = editor.icon,
                contentDescription = editor.title,
                tint = editor.accent,
                modifier = Modifier.size(27.dp)
            )
        }
        Column(modifier = Modifier.weight(1f)) {
            Text(editor.title, fontWeight = FontWeight.SemiBold, fontSize = 17.sp, color = Color(0xFF172334))
            Text(editor.subtitle, fontSize = 13.sp, color = Color(0xFF687586))
        }
        Text("›", fontSize = 26.sp, color = Color(0xFF9AA5B1))
    }
}
