import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:flutter/material.dart' as material; // Alias para no confundir con widgets de PDF

class PdfGenerator {
  
  // Función principal que llamaremos desde la pantalla
  static Future<void> generarReporteNutricional({
    required double peso,
    required String actividad,
    required int kcal,
    required int gramos,
    required String coste,
  }) async {
    
    // 1. Crear el documento PDF
    final pdf = pw.Document();

    // 2. Definir colores corporativos (Gold & Black)
    final PdfColor kGold = PdfColor.fromInt(0xFFD4AF37);
    final PdfColor kDark = PdfColor.fromInt(0xFF1E1E1E);

    // 3. Añadir una página
    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              // --- CABECERA ---
              pw.Header(
                level: 0,
                child: pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text("NUTRICIONE", style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold, color: kGold)),
                    pw.Text("Informe Veterinario", style: pw.TextStyle(fontSize: 18, color: PdfColors.grey700)),
                  ]
                )
              ),
              pw.SizedBox(height: 20),

              // --- DATOS DEL PACIENTE ---
              pw.Container(
                padding: const pw.EdgeInsets.all(10),
                decoration: pw.BoxDecoration(color: PdfColors.grey100, borderRadius: pw.BorderRadius.circular(5)),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text("DATOS DEL PACIENTE", style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 12)),
                    pw.Divider(color: kGold),
                    _filaDato("Peso Actual:", "$peso kg"),
                    _filaDato("Nivel de Actividad:", actividad),
                    _filaDato("Fecha:", DateTime.now().toString().split(' ')[0]),
                  ]
                )
              ),
              pw.SizedBox(height: 30),

              // --- RESULTADOS (Caja Principal) ---
              pw.Center(child: pw.Text("PLAN NUTRICIONAL RECOMENDADO", style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold))),
              pw.SizedBox(height: 10),
              
              pw.Container(
                width: double.infinity,
                padding: const pw.EdgeInsets.all(20),
                decoration: pw.BoxDecoration(
                  border: pw.Border.all(color: kGold, width: 2),
                  borderRadius: pw.BorderRadius.circular(10),
                ),
                child: pw.Column(
                  children: [
                    pw.Text("$gramos g", style: pw.TextStyle(fontSize: 40, fontWeight: pw.FontWeight.bold, color: kDark)),
                    pw.Text("Ración Diaria Recomendada", style: const pw.TextStyle(fontSize: 12, color: PdfColors.grey)),
                    pw.SizedBox(height: 15),
                    pw.Divider(),
                    pw.SizedBox(height: 15),
                    pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceEvenly,
                      children: [
                        pw.Column(children: [
                          pw.Text("$kcal", style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold)),
                          pw.Text("Kcal/día"),
                        ]),
                        pw.Column(children: [
                          pw.Text("$coste €", style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold)),
                          pw.Text("Coste estimado"),
                        ]),
                      ]
                    )
                  ]
                )
              ),

              pw.Spacer(),

              // --- PIE DE PÁGINA ---
              pw.Divider(color: PdfColors.grey),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text("Bio-Scan App v2.0", style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey)),
                  pw.Text("Generado automáticamente", style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey)),
                ]
              )
            ],
          );
        },
      ),
    );

    // 4. Abrir la vista previa nativa del móvil (Android/iOS)
    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
      name: 'Plan_Nutricional_BioScan.pdf', // Nombre del archivo al guardar
    );
  }

  // Helper para filas de texto
  static pw.Widget _filaDato(String label, String value) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 2),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(label),
          pw.Text(value, style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
        ]
      )
    );
  }
}