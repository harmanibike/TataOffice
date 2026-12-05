package com.tata.office

import android.net.Uri
import android.os.Bundle
import android.widget.Toast
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.activity.compose.rememberLauncherForActivityResult
import androidx.activity.result.contract.ActivityResultContracts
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
import androidx.compose.foundation.text.BasicTextField
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Description
import androidx.compose.material.icons.filled.GridOn
import androidx.compose.material.icons.filled.Slideshow
import androidx.compose.material3.Button
import androidx.compose.material3.ButtonDefaults
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedButton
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
import java.io.BufferedReader
import java.io.InputStreamReader

class MainActivity : ComponentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        setContent {
            MaterialTheme {
                TataOfficeApp(
                    readDocument = { uri -> readText(uri) },
                    writeDocument = { uri, text -> writeText(uri, text) },
                    showMessage = { message ->
                        Toast.makeText(this, message, Toast.LENGTH_SHORT).show()
                    }
                )
            }
        }
    }

    private fun readText(uri: Uri): String {
        return contentResolver.openInputStream(uri)?.use { input ->
            BufferedReader(InputStreamReader(input, Charsets.UTF_8)).use { it.readText() }
        } ?: ""
    }

    private fun writeText(uri: Uri, text: String) {
        contentResolver.openOutputStream(uri, "wt")?.use { output ->
            output.write(text.toByteArray(Charsets.UTF_8))
            output.flush()
        } ?: error("Tidak dapat membuka file untuk ditulis")
    }
}

private data class OfficeEditor(
    val title: String,
    val subtitle: String,
    val icon: ImageVector,
    val accent: Color
)

@Composable
private fun TataOfficeApp(
    readDocument: (Uri) -> String,
    writeDocument: (Uri, String) -> Unit,
    showMessage: (String) -> Unit
) {
    val editors = listOf(
        OfficeEditor("Tata Writer", "Dokumen dan tulisan", Icons.Default.Description, Color(0xFF2878D0)),
        OfficeEditor("Tata Sheets", "Tabel dan perhitungan", Icons.Default.GridOn, Color(0xFF16865A)),
        OfficeEditor("Tata Slides", "Presentasi", Icons.Default.Slideshow, Color(0xFFD87532))
    )

    var selectedEditor by remember { mutableStateOf<OfficeEditor?>(null) }
    var writerText by remember { mutableStateOf("") }
    var documentName by remember { mutableStateOf("Dokumen baru") }
    var isWriterOpen by remember { mutableStateOf(false) }

    val openTextFile = rememberLauncherForActivityResult(
        contract = ActivityResultContracts.OpenDocument()
    ) { uri ->
        if (uri != null) {
            runCatching { readDocument(uri) }
                .onSuccess { text ->
                    writerText = text
                    documentName = "Dokumen dibuka"
                    isWriterOpen = true
                    selectedEditor = editors.first()
                }
                .onFailure { showMessage("Gagal membuka file: ${it.localizedMessage ?: "kesalahan"}") }
        }
    }

    val saveTextFile = rememberLauncherForActivityResult(
        contract = ActivityResultContracts.CreateDocument("text/plain")
    ) { uri ->
        if (uri != null) {
            runCatching { writeDocument(uri, writerText) }
                .onSuccess { showMessage("Dokumen berhasil disimpan") }
                .onFailure { showMessage("Gagal menyimpan: ${it.localizedMessage ?: "kesalahan"}") }
        }
    }

    Surface(modifier = Modifier.fillMaxSize(), color = Color(0xFFF5F7FA)) {
        if (isWriterOpen) {
            WriterScreen(
                documentName = documentName,
                text = writerText,
                onTextChange = { writerText = it },
                onBack = { isWriterOpen = false; selectedEditor = null },
                onSave = { saveTextFile.launch("Dokumen-Tata.txt") }
            )
        } else if (selectedEditor == null) {
            Column(
                modifier = Modifier.fillMaxSize().padding(22.dp),
                verticalArrangement = Arrangement.spacedBy(18.dp)
            ) {
                Text("Tata Office", fontSize = 30.sp, fontWeight = FontWeight.Bold, color = Color(0xFF172334))
                Text("Ruang kerja produktif Anda", fontSize = 14.sp, color = Color(0xFF687586))
                Spacer(modifier = Modifier.height(4.dp))
                editors.forEach { editor ->
                    EditorCard(editor = editor) {
                        selectedEditor = editor
                        if (editor.title == "Tata Writer") {
                            writerText = ""
                            documentName = "Dokumen baru"
                            isWriterOpen = true
                        }
                    }
                }
                OutlinedButton(
                    onClick = { openTextFile.launch(arrayOf("text/plain")) },
                    modifier = Modifier.fillMaxWidth()
                ) {
                    Text("Buka dokumen teks")
                }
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
                Text("Editor ini sedang disiapkan.", color = Color(0xFF687586))
            }
        }
    }
}

@Composable
private fun WriterScreen(
    documentName: String,
    text: String,
    onTextChange: (String) -> Unit,
    onBack: () -> Unit,
    onSave: () -> Unit
) {
    Column(
        modifier = Modifier.fillMaxSize().padding(16.dp),
        verticalArrangement = Arrangement.spacedBy(12.dp)
    ) {
        Row(
            modifier = Modifier.fillMaxWidth(),
            verticalAlignment = Alignment.CenterVertically,
            horizontalArrangement = Arrangement.SpaceBetween
        ) {
            Text("‹ Kembali", color = Color(0xFF2878D0), modifier = Modifier.clickable(onClick = onBack))
            Button(
                onClick = onSave,
                colors = ButtonDefaults.buttonColors(containerColor = Color(0xFF2878D0))
            ) { Text("Simpan") }
        }
        Text("Tata Writer", fontSize = 25.sp, fontWeight = FontWeight.Bold, color = Color(0xFF172334))
        Text(documentName, fontSize = 13.sp, color = Color(0xFF687586))
        Box(
            modifier = Modifier.fillMaxSize().background(Color.White, RoundedCornerShape(12.dp)).padding(18.dp)
        ) {
            if (text.isEmpty()) {
                Text("Mulai mengetik di sini...", color = Color(0xFF9AA5B1))
            }
            BasicTextField(
                value = text,
                onValueChange = onTextChange,
                modifier = Modifier.fillMaxSize(),
                textStyle = androidx.compose.ui.text.TextStyle(
                    color = Color(0xFF172334),
                    fontSize = 16.sp,
                    lineHeight = 25.sp
                )
            )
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
