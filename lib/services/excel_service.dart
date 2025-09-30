import 'dart:io';
import 'dart:typed_data';
import 'package:excel/excel.dart';
import 'package:file_picker/file_picker.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import 'package:universal_html/html.dart' as html;

class ExcelService {
  static final ExcelService _instance = ExcelService._internal();
  factory ExcelService() => _instance;
  ExcelService._internal();

  // Exportar trabajadores a Excel
  Future<String?> exportToExcel(List<Map<String, dynamic>> trabajadores) async {
    try {
      var excel = Excel.createExcel();
      Sheet sheetObject = excel['Trabajadores'];

      // Encabezados
      sheetObject.cell(CellIndex.indexByString('A1')).value = TextCellValue(
        'ID',
      );
      sheetObject.cell(CellIndex.indexByString('B1')).value = TextCellValue(
        'Nombre',
      );
      sheetObject.cell(CellIndex.indexByString('C1')).value = TextCellValue(
        'Número',
      );
      sheetObject.cell(CellIndex.indexByString('D1')).value = TextCellValue(
        'Área',
      );
      sheetObject.cell(CellIndex.indexByString('E1')).value = TextCellValue(
        'Teléfono',
      );
      sheetObject.cell(CellIndex.indexByString('F1')).value = TextCellValue(
        'Correo',
      );
      sheetObject.cell(CellIndex.indexByString('G1')).value = TextCellValue(
        'Titulado',
      );
      sheetObject.cell(CellIndex.indexByString('H1')).value = TextCellValue(
        'Estado',
      );

      // Datos
      for (int i = 0; i < trabajadores.length; i++) {
        final trabajador = trabajadores[i];
        final row = i + 2;

        sheetObject.cell(CellIndex.indexByString('A$row')).value =
            TextCellValue(trabajador['id'].toString());
        sheetObject.cell(CellIndex.indexByString('B$row')).value =
            TextCellValue(trabajador['nombre'] ?? '');
        sheetObject.cell(CellIndex.indexByString('C$row')).value =
            TextCellValue(trabajador['numero'] ?? '');
        sheetObject.cell(CellIndex.indexByString('D$row')).value =
            TextCellValue(trabajador['area'] ?? '');
        sheetObject.cell(CellIndex.indexByString('E$row')).value =
            TextCellValue(trabajador['telefono'] ?? '');
        sheetObject.cell(CellIndex.indexByString('F$row')).value =
            TextCellValue(trabajador['correo'] ?? '');
        sheetObject.cell(CellIndex.indexByString('G$row')).value =
            TextCellValue((trabajador['titulado'] ?? 0) == 1 ? 'Titulado' : 'No titulado');
        sheetObject.cell(CellIndex.indexByString('H$row')).value =
            TextCellValue(trabajador['activo'] == 1 ? 'Activo' : 'Inactivo');
      }

      // Ajustar anchos
      sheetObject.setColumnWidth(0, 8);
      sheetObject.setColumnWidth(1, 20);
      sheetObject.setColumnWidth(2, 15);
      sheetObject.setColumnWidth(3, 20);
      sheetObject.setColumnWidth(4, 15);
      sheetObject.setColumnWidth(5, 25);
      sheetObject.setColumnWidth(6, 15);
      sheetObject.setColumnWidth(7, 12);

      return await _saveAndOpenExcel(excel, "trabajadores");
    } catch (e) {
      print('Error exportando a Excel: $e');
      return null;
    }
  }

  // Guardar archivo Excel y abrirlo
  Future<String?> _saveAndOpenExcel(Excel excel, String fileName) async {
    try {
      var fileBytes = excel.save();
      if (fileBytes == null) return null;

      if (Platform.isAndroid || Platform.isIOS) {
        Directory? directory;
        if (Platform.isAndroid) {
          directory = await getDownloadsDirectory();
          directory ??= await getExternalStorageDirectory();
        } else {
          directory = await getApplicationDocumentsDirectory();
        }

        final filePath =
            "${directory!.path}//trabajadores_${DateTime.now().millisecondsSinceEpoch}.xlsx";
        final file = File(filePath);
        await file.writeAsBytes(fileBytes);

        // abrir automáticamente
        await OpenFilex.open(filePath);

        return "Archivo guardado exitosamente";
      } else {
        // En web, descarga automática
        final blob = html.Blob([
          fileBytes,
        ], 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet');
        final url = html.Url.createObjectUrlFromBlob(blob);
        final anchor = html.document.createElement('a') as html.AnchorElement
          ..href = url
          ..style.display = 'none'
          ..download = '$fileName.xlsx';
        html.document.body?.children.add(anchor);
        anchor.click();
        html.document.body?.children.remove(anchor);
        html.Url.revokeObjectUrl(url);
        return "Archivo descargado exitosamente";
      }
    } catch (e) {
      print("Error guardando/abriendo Excel: $e");
      return null;
    }
  }

  // Importar trabajadores desde Excel
  Future<List<Map<String, dynamic>>> importFromExcel() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['xlsx', 'xls'],
      );

      if (result != null && result.files.isNotEmpty) {
        Uint8List? fileBytes = result.files.first.bytes;
        if (fileBytes != null) {
          var excel = Excel.decodeBytes(fileBytes);
          return _parseExcelData(excel);
        }
      }
      return [];
    } catch (e) {
      print('Error importando desde Excel: $e');
      return [];
    }
  }

  List<Map<String, dynamic>> _parseExcelData(Excel excel) {
    List<Map<String, dynamic>> trabajadores = [];

    try {
      Sheet? sheet = excel['Trabajadores'];
      if (sheet == null && excel.tables.isNotEmpty) {
        sheet = excel[excel.tables.keys.first];
      }
      if (sheet == null) return trabajadores;

      for (var row in sheet.rows.skip(1)) {
        if (row.length >= 8) {
          try {
            Map<String, dynamic> trabajador = {
              'id': 0,
              'nombre': _getCellValue(row[1]) ?? '',
              'numero': _getCellValue(row[2]) ?? '',
              'area': _getCellValue(row[3]) ?? '',
              'telefono': _getCellValue(row[4]) ?? '',
              'correo': _getCellValue(row[5]) ?? '',
              'titulado': _getCellValue(row[6])?.toLowerCase() == 'titulado'
                  ? 1
                  : 0,
              'activo': _getCellValue(row[7])?.toLowerCase() == 'activo'
                  ? 1
                  : 0,
            };

            if (trabajador['nombre'].toString().isNotEmpty) {
              trabajadores.add(trabajador);
            }
          } catch (e) {
            print('Error parseando fila: $e');
            continue;
          }
        } else if (row.length >= 7) {
          // Compatibilidad con archivos antiguos sin campo titulado
          try {
            Map<String, dynamic> trabajador = {
              'id': 0,
              'nombre': _getCellValue(row[1]) ?? '',
              'numero': _getCellValue(row[2]) ?? '',
              'area': _getCellValue(row[3]) ?? '',
              'telefono': _getCellValue(row[4]) ?? '',
              'correo': _getCellValue(row[5]) ?? '',
              'titulado': 0, // Valor por defecto para archivos antiguos
              'activo': _getCellValue(row[6])?.toLowerCase() == 'activo'
                  ? 1
                  : 0,
            };

            if (trabajador['nombre'].toString().isNotEmpty) {
              trabajadores.add(trabajador);
            }
          } catch (e) {
            print('Error parseando fila (formato antiguo): $e');
            continue;
          }
        }
      }
    } catch (e) {
      print('Error parseando Excel: $e');
    }

    return trabajadores;
  }

  String? _getCellValue(dynamic cell) {
    if (cell == null) return null;
    return cell.value?.toString().trim();
  }

  // Crear plantilla de Excel
  Future<String?> createTemplate() async {
    try {
      var excel = Excel.createExcel();
      Sheet sheetObject = excel['Trabajadores'];

      // Encabezados
      sheetObject.cell(CellIndex.indexByString('A1')).value = TextCellValue(
        'ID',
      );
      sheetObject.cell(CellIndex.indexByString('B1')).value = TextCellValue(
        'Nombre',
      );
      sheetObject.cell(CellIndex.indexByString('C1')).value = TextCellValue(
        'Número',
      );
      sheetObject.cell(CellIndex.indexByString('D1')).value = TextCellValue(
        'Área',
      );
      sheetObject.cell(CellIndex.indexByString('E1')).value = TextCellValue(
        'Teléfono',
      );
      sheetObject.cell(CellIndex.indexByString('F1')).value = TextCellValue(
        'Correo',
      );
      sheetObject.cell(CellIndex.indexByString('G1')).value = TextCellValue(
        'Titulado',
      );
      sheetObject.cell(CellIndex.indexByString('H1')).value = TextCellValue(
        'Estado',
      );

      // Ejemplo
      sheetObject.cell(CellIndex.indexByString('A2')).value = TextCellValue(
        '1',
      );
      sheetObject.cell(CellIndex.indexByString('B2')).value = TextCellValue(
        'Juan Pérez',
      );
      sheetObject.cell(CellIndex.indexByString('C2')).value = TextCellValue(
        'EMP001',
      );
      sheetObject.cell(CellIndex.indexByString('D2')).value = TextCellValue(
        'Ventas',
      );
      sheetObject.cell(CellIndex.indexByString('E2')).value = TextCellValue(
        '555-0123',
      );
      sheetObject.cell(CellIndex.indexByString('F2')).value = TextCellValue(
        'juan@empresa.com',
      );
      sheetObject.cell(CellIndex.indexByString('G2')).value = TextCellValue(
        'Titulado',
      );
      sheetObject.cell(CellIndex.indexByString('H2')).value = TextCellValue(
        'Activo',
      );

      return await _saveAndOpenExcel(excel, "plantilla_trabajadores");
    } catch (e) {
      print('Error creando plantilla: $e');
      return null;
    }
  }
}
