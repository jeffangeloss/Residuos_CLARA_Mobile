import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Paleta y tipografías de CLARA+.
///
/// Reproduce la maqueta `clara+---gestión-de-residuos`, que es la referencia
/// visual aprobada: fondo oscuro de sala técnica, naranja institucional ULima
/// como única acción, y monoespaciada para todo dato que se lea o se transcriba
/// —códigos, pesos, pH—. Un cero y una O no pueden confundirse en una etiqueta
/// que acompaña a un residuo peligroso.
class AppColores {
  /// Fondo de la aplicación.
  static const Color fondo = Color(0xFF0E141D);

  /// Superficie de tarjeta sobre el fondo.
  static const Color superficie = Color(0xFF1A202A);

  /// Superficie elevada: cabeceras de sección y filas destacadas.
  static const Color superficieAlta = Color(0xFF242A34);

  /// Superficie de control: botones secundarios y estados sobre el ratón.
  static const Color control = Color(0xFF2F3540);

  /// Hueco: campos de formulario y lecturas hundidas.
  static const Color hueco = Color(0xFF080E18);

  /// Naranja institucional. Es la única acción principal de la app.
  static const Color naranja = Color(0xFFEE7623);

  /// Texto sobre naranja. Es marrón muy oscuro, no negro: sobre el naranja
  /// institucional da más contraste que el negro puro sin vibrar.
  static const Color sobreNaranja = Color(0xFF532200);

  /// Texto principal.
  static const Color texto = Color(0xFFDDE2F0);

  /// Texto secundario y etiquetas de campo.
  static const Color textoTenue = Color(0xFFDEC0B2);

  /// Peligro: incompatibilidades y responsables de generación.
  static const Color peligro = Color(0xFFFFB4AB);
  static const Color peligroFondo = Color(0xFF2A0E10);
  static const Color peligroIntenso = Color(0xFF93000A);

  /// Informativo: categorías y quien elabora la declaración.
  static const Color info = Color(0xFF9CB7DD);
  static const Color infoFondo = Color(0xFF2D4869);

  /// Confirmación: confianza alta y veredicto compatible.
  static const Color seguro = Color(0xFF81C784);
  static const Color seguroFondo = Color(0xFF1B3E20);

  /// Borde tenue de tarjetas y separadores.
  static const Color borde = Color(0x14FFFFFF);
  static const Color bordeMarcado = Color(0x33FFFFFF);

  /// Color del nivel de confianza de la clasificación.
  static Color deConfianza(String confianza) {
    switch (confianza) {
      case 'Alto':
        return seguro;
      case 'Medio':
        return naranja;
      default:
        return peligro;
    }
  }

  static Color fondoDeConfianza(String confianza) {
    switch (confianza) {
      case 'Alto':
        return seguroFondo;
      case 'Medio':
        return sobreNaranja;
      default:
        return peligroIntenso;
    }
  }

  /// Color del veredicto de compatibilidad en el punto de acopio.
  static Color deVeredicto(String veredicto) {
    switch (veredicto) {
      case 'COMPATIBLE':
        return seguro;
      case 'SEGREGAR':
        return naranja;
      default:
        return peligro;
    }
  }
}

/// Tipografías. Dos familias con papeles distintos, no por decoración:
/// Hanken Grotesk para leer, JetBrains Mono para todo lo que se transcribe.
class AppTipografia {
  static TextStyle titulo({double tam = 18, Color? color}) => GoogleFonts.hankenGrotesk(
        fontSize: tam,
        fontWeight: FontWeight.w800,
        color: color ?? AppColores.texto,
      );

  static TextStyle cuerpo({double tam = 14, Color? color, FontWeight? peso}) =>
      GoogleFonts.hankenGrotesk(
        fontSize: tam,
        fontWeight: peso ?? FontWeight.w400,
        color: color ?? AppColores.texto,
      );

  /// Códigos, pesos, pH y fechas: todo lo que alguien puede llegar a copiar.
  static TextStyle dato({double tam = 12, Color? color, FontWeight? peso}) =>
      GoogleFonts.jetBrainsMono(
        fontSize: tam,
        fontWeight: peso ?? FontWeight.w400,
        color: color ?? AppColores.texto,
      );

  /// Etiqueta de campo: versalitas espaciadas, como en el formato impreso.
  static TextStyle etiqueta({double tam = 10, Color? color}) => GoogleFonts.jetBrainsMono(
        fontSize: tam,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.1,
        color: color ?? AppColores.textoTenue,
      );

  /// Lectura grande de balanza.
  static TextStyle lectura({double tam = 36, Color? color}) => GoogleFonts.jetBrainsMono(
        fontSize: tam,
        fontWeight: FontWeight.w800,
        color: color ?? AppColores.naranja,
      );
}

class AppTema {
  static ThemeData get oscuro {
    final base = ThemeData.dark(useMaterial3: true);

    return base.copyWith(
      scaffoldBackgroundColor: AppColores.fondo,
      colorScheme: base.colorScheme.copyWith(
        primary: AppColores.naranja,
        onPrimary: AppColores.sobreNaranja,
        secondary: AppColores.info,
        surface: AppColores.superficie,
        onSurface: AppColores.texto,
        error: AppColores.peligro,
      ),
      textTheme: GoogleFonts.hankenGroteskTextTheme(base.textTheme).apply(
        bodyColor: AppColores.texto,
        displayColor: AppColores.texto,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColores.fondo,
        foregroundColor: AppColores.texto,
        elevation: 0,
        centerTitle: true,
      ),
      dividerTheme: const DividerThemeData(color: AppColores.borde, thickness: 1),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColores.naranja,
          foregroundColor: AppColores.sobreNaranja,
          minimumSize: const Size.fromHeight(48),
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          textStyle: AppTipografia.etiqueta(tam: 12),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColores.textoTenue,
          minimumSize: const Size.fromHeight(48),
          side: const BorderSide(color: AppColores.infoFondo),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          textStyle: AppTipografia.etiqueta(tam: 12),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColores.fondo,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        hintStyle: AppTipografia.dato(color: AppColores.textoTenue.withValues(alpha: 0.5)),
        border: _borde(AppColores.borde),
        enabledBorder: _borde(AppColores.borde),
        focusedBorder: _borde(AppColores.naranja, ancho: 1.5),
        errorBorder: _borde(AppColores.peligro),
        focusedErrorBorder: _borde(AppColores.peligro, ancho: 1.5),
      ),
      dropdownMenuTheme: DropdownMenuThemeData(
        menuStyle: MenuStyle(
          backgroundColor: WidgetStateProperty.all(AppColores.superficie),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColores.superficieAlta,
        contentTextStyle: AppTipografia.dato(),
        behavior: SnackBarBehavior.floating,
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppColores.naranja,
      ),
    );
  }

  static OutlineInputBorder _borde(Color color, {double ancho = 1}) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: color, width: ancho),
      );
}
