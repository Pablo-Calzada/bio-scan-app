import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw; 
import 'package:printing/printing.dart';

// Clase encargada de la lógica de generación y previsualización de informes PDF.
class PdfGenerator {
  
  // Genera un reporte nutricional profesional basado en los datos calculados.
  // Requiere peso, nivel de actividad, calorías, gramos de ración y coste estimado.
  static Future<void> generarReporteNutricional({
    required double peso,
    required String actividad,
    required int kcal,
    required int gramos,
    required String coste,
  }) async {
    
    // 1. CARGA DE FUENTES DINÁMICAS
    // Es vital cargar fuentes que soporten caracteres especiales (tildes, ñ)
    final fontRegular = await PdfGoogleFonts.openSansRegular();
    final fontBold = await PdfGoogleFonts.openSansBold();

    // Creamos el objeto del documento PDF
    final pdf = pw.Document();

    // DEFINICIÓN DE COLORES CORPORATIVOS (Identidad visual BIO-SCAN)
    final PdfColor kGold = PdfColor.fromInt(0xFFD4AF37); 
    final PdfColor kDark = PdfColor.fromInt(0xFF1E1E1E); 

    // Agregamos la página al documento
    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,

        // 2. CONFIGURACIÓN DEL TEMA
        // Aplicamos las fuentes cargadas para que todo el PDF las use por defecto.
        theme: pw.ThemeData.withFont(
          base: fontRegular,
          bold: fontBold,
        ),
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [

              // --- CABECERA DEL INFORME ---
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

              // --- BLOQUE: DATOS DEL PACIENTE ---
              // Contenedor sombreado con la información básica recolectada en el Bio-Scan.
              pw.Container(
                padding: const pw.EdgeInsets.all(10),
                decoration: pw.BoxDecoration(color: PdfColors.grey100, borderRadius: pw.BorderRadius.circular(5)),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text("DATOS DEL PACIENTE", style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 12)),
                    pw.Divider(color: kGold), // Línea divisoria en dorado
                    _filaDato("Peso Actual:", "$peso kg"),
                    _filaDato("Nivel de Actividad:", actividad),
                    _filaDato("Fecha del Análisis:", DateTime.now().toString().split(' ')[0]),
                  ]
                )
              ),
              pw.SizedBox(height: 30),

              // --- BLOQUE: RESULTADOS NUTRICIONALES ---
              pw.Center(child: pw.Text("PLAN NUTRICIONAL RECOMENDADO", style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold))),
              pw.SizedBox(height: 10),
              
              // Cuadro destacado con el resultado principal (Gramos de comida)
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
                    
                    // Fila con detalles de energía y economía
                    pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceEvenly,
                      children: [
                        pw.Column(children: [
                          pw.Text("$kcal", style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold)),
                          pw.Text("Kcal/día", style: const pw.TextStyle(fontSize: 10)),
                        ]),
                        pw.Column(children: [
                          pw.Text("$coste €", style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold)),
                          pw.Text("Coste diario est.", style: const pw.TextStyle(fontSize: 10)),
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
                  pw.Text("Documento generado automáticamente por el sistema NUTRICIONE", style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey)),
                ]
              )
            ],
          );
        },
      ),
    );

    // 3. LANZAMIENTO DE LA PREVISUALIZACIÓN/IMPRESIÓN
    // Abre el menú nativo del dispositivo para imprimir, compartir o guardar como PDF.
    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
      name: 'Plan_Nutricional_BioScan.pdf',
    );
  }

  /// Widget auxiliar para crear filas de datos alineadas (Etiqueta a la izquierda, Valor a la derecha).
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