// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get save => 'Guardar';

  @override
  String get cancel => 'Cancelar';

  @override
  String get delete => 'Eliminar';

  @override
  String get required => 'Obligatorio';

  @override
  String get retry => 'Reintentar';

  @override
  String get dismiss => 'Descartar';

  @override
  String get ok => 'Aceptar';

  @override
  String get seeAll => 'Ver todo';

  @override
  String get back => 'Atrás';

  @override
  String get navSearch => 'Buscar';

  @override
  String get navProfile => 'Perfil';

  @override
  String get navItineraries => 'Itinerarios';

  @override
  String get navFeed => 'Feed';

  @override
  String get navSaved => 'Guardados';

  @override
  String get saveItineraryTooltip => 'Guardar itinerario';

  @override
  String get unsaveItineraryTooltip => 'Quitar de guardados';

  @override
  String get savedItinerariesTitle => 'Guardados';

  @override
  String get noSavedItinerariesYet =>
      'Aún no tienes itinerarios guardados. Toca el marcador en cualquier itinerario para guardarlo aquí.';

  @override
  String get searchSavedHint => 'Buscar en guardados…';

  @override
  String get savedSearchNoResults =>
      'Ningún itinerario guardado coincide con tu búsqueda.';

  @override
  String get feedTitle => 'Descubrir';

  @override
  String get feedTabTop => 'Destacados';

  @override
  String get feedTabRecent => 'Recientes';

  @override
  String get feedEmpty => 'Aún no hay itinerarios públicos. ¡Vuelve pronto!';

  @override
  String get feedTopEmpty =>
      'Aún no hay suficientes viajes valorados: consulta Recientes.';

  @override
  String get offlineBanner =>
      '¡Estás sin conexión! Algunas funciones pueden no estar disponibles.';

  @override
  String get offlineActionTitle => 'Estás sin conexión';

  @override
  String get offlineActionMessage =>
      'No se pueden hacer cambios sin conexión a internet. Vuelve a conectarte e inténtalo de nuevo.';

  @override
  String get downloadBanner =>
      'Para una mejor experiencia, descarga la app de Ntripi.';

  @override
  String get downloadBannerButton => 'Descargar';

  @override
  String get loginTitle => 'Bienvenido de nuevo';

  @override
  String get loginSubtitle => 'Inicia sesión para continuar tu viaje';

  @override
  String get signInToOpenTrip =>
      'Inicia sesión o crea una cuenta gratuita para abrir el itinerario que te enviaron.';

  @override
  String get signInToOpenProfile =>
      'Inicia sesión o crea una cuenta gratuita para abrir el perfil que te enviaron.';

  @override
  String get loginEmailLabel => 'Correo o nombre de usuario';

  @override
  String get loginEmailHelp =>
      'Inicia sesión con el correo con el que te registraste o con tu @usuario.';

  @override
  String get loginEmailHint => 'tu@ejemplo.com o @usuario';

  @override
  String get loginPasswordLabel => 'Contraseña';

  @override
  String get loginPasswordHelp =>
      'La contraseña de tu cuenta. Toca el icono del ojo para mostrarla u ocultarla.';

  @override
  String get loginForgotPassword => '¿Olvidaste tu contraseña?';

  @override
  String get loginSignIn => 'Iniciar sesión';

  @override
  String get loginNoAccount => '¿No tienes cuenta? ';

  @override
  String get loginSignUp => 'Regístrate';

  @override
  String get loginOrWithEmail => 'o con tu correo';

  @override
  String loginContinueWithProvider(String provider) {
    return 'Continuar con $provider';
  }

  @override
  String googleSignInUnavailableLogin(String address) {
    return 'El inicio de sesión con Google no está disponible en este dispositivo. Inicia sesión con tu correo y tu contraseña, o con Google desde un navegador, en $address.';
  }

  @override
  String get googleSignInUnavailableVerify =>
      'El inicio de sesión con Google no está disponible en este dispositivo. Usa el correo de verificación.';

  @override
  String get googleSignInUnavailableUsePassword =>
      'El inicio de sesión con Google no está disponible en este dispositivo. Usa tu contraseña.';

  @override
  String googleSignInUnavailableDeleteInBrowser(String address) {
    return 'El inicio de sesión con Google no está disponible en este dispositivo. Aun así, puedes eliminar tu cuenta desde un navegador, en $address.';
  }

  @override
  String get googleSignInInterrupted =>
      'El inicio de sesión con Google se interrumpió. Comprueba tu red e inténtalo de nuevo.';

  @override
  String get registerTitle => 'Crear cuenta';

  @override
  String get registerSubtitle =>
      'Únete a miles de exploradores que comparten rutas';

  @override
  String get registerDisplayName => 'Nombre visible';

  @override
  String get registerDisplayNameHelp =>
      'Cómo aparece tu nombre ante los demás. Hasta 50 caracteres, cualquier idioma y emojis. Si lo dejas vacío, se usa @usuario.';

  @override
  String get registerDisplayNameHint => 'Tu nombre';

  @override
  String get registerUsername => 'Nombre de usuario *';

  @override
  String get registerUsernameHelp =>
      'Tu @usuario único. Solo minúsculas, números y guiones bajos. No se puede cambiar después.';

  @override
  String get registerUsernameHint => 'tuusuario';

  @override
  String get registerDob => 'Fecha de nacimiento *';

  @override
  String get registerDobHelp =>
      'Ntripi es para personas de 16 años o más. Te la pedimos una sola vez, nunca aparece en tu perfil y los demás usuarios nunca la ven.';

  @override
  String get registerDobHint => 'Selecciona tu fecha de nacimiento';

  @override
  String get registerDobRequired => 'Tu fecha de nacimiento es obligatoria.';

  @override
  String registerDobTooYoung(int age) {
    return 'Debes tener al menos $age años para usar Ntripi.';
  }

  @override
  String get dobPickerHelp => 'Selecciona tu fecha de nacimiento';

  @override
  String get dobFromGoogle => 'Obtenida de tu cuenta de Google';

  @override
  String get googleConsentDobLabel => 'Fecha de nacimiento';

  @override
  String get acceptTermsDobPrompt =>
      'También necesitamos tu fecha de nacimiento. Ntripi es para personas de 16 años o más.';

  @override
  String get errorUnderage => 'Debes tener al menos 16 años para usar Ntripi.';

  @override
  String get errorDobRequired =>
      'Se necesita una fecha de nacimiento para continuar.';

  @override
  String get registerEmail => 'Correo *';

  @override
  String get registerEmailHelp =>
      'Se usa para iniciar sesión y recuperar tu cuenta. Nunca lo mostramos públicamente.';

  @override
  String get registerEmailHint => 'tu@ejemplo.com';

  @override
  String get registerEmailRequired => 'El correo es obligatorio.';

  @override
  String get registerEmailInvalid => 'Introduce un correo válido.';

  @override
  String get registerPassword => 'Contraseña *';

  @override
  String get registerPasswordHelp =>
      'Al menos 8 caracteres con al menos un número.';

  @override
  String get registerPasswordHint => 'Mín. 8 caracteres';

  @override
  String get registerPasswordRequired => 'La contraseña es obligatoria.';

  @override
  String get registerPasswordTooShort => 'Debe tener al menos 8 caracteres.';

  @override
  String get registerPasswordNoDigit => 'Debe contener al menos un número.';

  @override
  String get passwordTooLong =>
      'La contraseña es demasiado larga: hasta 72 caracteres (menos con letras no latinas).';

  @override
  String get registerConfirmPassword => 'Confirmar contraseña *';

  @override
  String get registerConfirmPasswordHelp =>
      'Escribe tu contraseña de nuevo para asegurarte de que coincide.';

  @override
  String get registerConfirmRequired => 'Confirma tu contraseña.';

  @override
  String get registerConfirmMismatch => 'Las contraseñas no coinciden.';

  @override
  String get registerTosAgree => 'Acepto los ';

  @override
  String get registerTos => 'Términos del servicio';

  @override
  String get registerTosComma => ', las ';

  @override
  String get registerGuidelines => 'Normas de la comunidad';

  @override
  String get registerTosAnd => ' y la ';

  @override
  String get registerPrivacyPolicy => 'Política de privacidad';

  @override
  String get registerTosSuffix => '. ';

  @override
  String get registerTosProhibited =>
      'Entiendo que el contenido objetable y el comportamiento abusivo están terminantemente prohibidos.';

  @override
  String get registerTosHelp =>
      'Debes aceptar los Términos del servicio, las Normas de la comunidad y la Política de privacidad para crear una cuenta. Toca los enlaces destacados para leerlos.';

  @override
  String get registerTosRequired =>
      'Debes aceptar los Términos del servicio y las Normas de la comunidad.';

  @override
  String get registerTosTitle => 'Términos del servicio';

  @override
  String get registerGuidelinesTitle => 'Normas de la comunidad';

  @override
  String get legalDocLoadFailed =>
      'No hemos podido cargar este documento. Comprueba tu conexión e inténtalo de nuevo.';

  @override
  String get legalDocOpenInBrowser => 'Abrir en el navegador';

  @override
  String get googleTosTitle => 'Un paso más';

  @override
  String get googleTosSubtitle =>
      'Estás creando una cuenta nueva de Ntripi. Acepta nuestras condiciones para continuar.';

  @override
  String get googleTosAccept => 'Aceptar y continuar';

  @override
  String get acceptTermsTitle => 'Nuestras condiciones han cambiado';

  @override
  String get acceptTermsBody =>
      'Hemos actualizado nuestras Condiciones de uso, Normas de la comunidad y Política de privacidad. Léelas y acéptalas para seguir usando Ntripi.';

  @override
  String get acceptTermsButton => 'Aceptar y continuar';

  @override
  String get registerCreateAccount => 'Crear cuenta';

  @override
  String get registerAlreadyHaveAccount => '¿Ya tienes cuenta? ';

  @override
  String get registerSignIn => 'Inicia sesión';

  @override
  String get followers => 'Seguidores';

  @override
  String get following => 'Siguiendo';

  @override
  String get latestTrip => 'ÚLTIMO VIAJE';

  @override
  String get whereIveBeen => 'DÓNDE HE ESTADO';

  @override
  String get noStopsYet => 'Aún no hay paradas';

  @override
  String get addFirstStop => 'Añadir la primera parada';

  @override
  String get addStopHintTitle => 'Añade tus paradas';

  @override
  String get addStopHintMessage =>
      'Para añadir paradas, toca Editar ✎ en la parte superior.';

  @override
  String get addCoverHintMessage =>
      'Para añadir una imagen de portada, toca este botón en la parte superior.';

  @override
  String get longPressEditHintTitle => 'Mantén pulsado para editar';

  @override
  String get longPressEditHintMessage =>
      'Mantén pulsada cualquier parte de tu viaje — la portada, una anotación, una parada — para editarla directamente.';

  @override
  String get addProfilePhoto => 'Añade una foto de perfil';

  @override
  String get addAvatarHintMessage =>
      'Para añadir una foto de perfil, toca este botón en la parte superior.';

  @override
  String stopCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count paradas',
      one: '$count parada',
    );
    return '$_temp0';
  }

  @override
  String get expand => 'Expandir';

  @override
  String get tapToSeeStops => 'Toca para ver las paradas';

  @override
  String get coverImageSection => 'Imagen de portada';

  @override
  String get coverImageUrlLabel => 'URL de la imagen de portada';

  @override
  String get uploadCoverImage => 'Subir imagen de portada';

  @override
  String followRequestsBannerTitle(int count) {
    return 'Solicitudes de seguimiento ($count)';
  }

  @override
  String get tapToReview => 'Toca para revisar';

  @override
  String get editProfileTooltip => 'Editar perfil';

  @override
  String get openProfileTooltip => 'Ver perfil';

  @override
  String get settingsTooltip => 'Ajustes';

  @override
  String get shareProfileTooltip => 'Compartir perfil';

  @override
  String get couldNotLoadItineraries =>
      'No se pudieron cargar los itinerarios.';

  @override
  String get whereTheyveBeen => 'DÓNDE HA ESTADO';

  @override
  String get itinerariesSectionHeader => 'ITINERARIOS';

  @override
  String get noPublicItinerariesYet => 'Aún no hay itinerarios públicos.';

  @override
  String get accountIsPrivateTitle => 'Esta cuenta es privada';

  @override
  String get followRequestSentTitle => 'Solicitud enviada';

  @override
  String get followRequestPendingMessage =>
      'Cuando acepte tu solicitud, verás sus itinerarios, paradas y mapa de viajes.';

  @override
  String followToSeeMessage(String handle) {
    return 'Sigue a $handle para ver sus itinerarios, paradas y mapa de viajes.';
  }

  @override
  String get editProfileTitle => 'Editar perfil';

  @override
  String get uploadPhoto => 'Subir foto';

  @override
  String get identitySection => 'Identidad';

  @override
  String get displayNameLabel => 'Nombre visible';

  @override
  String get usernameLabel => 'Nombre de usuario';

  @override
  String get bioLabel => 'BIOGRAFÍA';

  @override
  String get bioHelpMessage =>
      'Una breve descripción. Admite markdown **negrita** y emojis.';

  @override
  String get addBioLabel => 'Añade una biografía';

  @override
  String get avatarUrlLabel => 'URL del avatar';

  @override
  String get travelIdentitySection => 'Identidad de viajero';

  @override
  String get passportLabel => 'Pasaporte';

  @override
  String get livesInLabel => 'Vive en';

  @override
  String get languagesLabel => 'Idiomas';

  @override
  String maxLanguagesReached(int count) {
    return 'Puedes añadir hasta $count idiomas.';
  }

  @override
  String get privacySection => 'Privacidad';

  @override
  String get securitySection => 'Seguridad';

  @override
  String get dangerZoneSection => 'Zona de peligro';

  @override
  String get privateAccountLabel => 'Cuenta privada';

  @override
  String get privateAccountSubtitle =>
      'Las personas deben solicitar seguirte para ver tus itinerarios.';

  @override
  String get switchToPublicTitle => '¿Cambiar a pública?';

  @override
  String switchToPublicMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Tienes $count solicitudes de seguimiento pendientes. Al cambiar a pública, se aceptarán todas automáticamente. ¿Continuar?',
      one:
          'Tienes 1 solicitud de seguimiento pendiente. Al cambiar a pública, se aceptará automáticamente. ¿Continuar?',
    );
    return '$_temp0';
  }

  @override
  String get switchToPublicButton => 'Cambiar a pública';

  @override
  String get planFirstJourney => 'Planifica tu primer viaje';

  @override
  String get planFirstJourneyHint =>
      'Añade paradas, tramos de transporte y notas. Compártelo con amigos o mantenlo privado.';

  @override
  String get createItinerary => 'Crear itinerario';

  @override
  String get needInspiration => '¿Necesitas inspiración?';

  @override
  String get browseForIdeas =>
      'Explora el feed de la comunidad en busca de ideas.';

  @override
  String get settingsTitle => 'Ajustes';

  @override
  String get settingsAccount => 'Cuenta';

  @override
  String get settingsNotifications => 'Notificaciones';

  @override
  String get settingsNotificationsOn => 'Activadas';

  @override
  String get settingsNotificationsOff => 'Desactivadas';

  @override
  String get settingsLanguage => 'Idioma';

  @override
  String get settingsTheme => 'Tema';

  @override
  String get settingsSoundEffects => 'Efectos de sonido';

  @override
  String get settingsSoundEffectsDetail =>
      'Reproducir sonidos breves en las acciones de la aplicación';

  @override
  String get settingsHaptics => 'Vibración';

  @override
  String get settingsHapticsDetail =>
      'Vibrar junto con los sonidos y las acciones clave';

  @override
  String get settingsSupport => 'Ayuda';

  @override
  String get settingsHelpCenter => 'Centro de ayuda';

  @override
  String get settingsAbout => 'Acerca de Ntripi';

  @override
  String get settingsTerms => 'Términos y privacidad';

  @override
  String get settingsLogout => 'Cerrar sesión';

  @override
  String get settingsDeleteAccount => 'Eliminar cuenta';

  @override
  String get logoutConfirmTitle => 'Cerrar sesión';

  @override
  String get logoutConfirmMessage => '¿Seguro que quieres cerrar sesión?';

  @override
  String get logoutConfirmButton => 'Cerrar sesión';

  @override
  String get languagePickerTitle => 'Idioma';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageFrench => 'Français';

  @override
  String get languageArabic => 'العربية';

  @override
  String get languageSpanish => 'Español';

  @override
  String get languageGerman => 'Deutsch';

  @override
  String get languageChinese => '简体中文';

  @override
  String get themePickerTitle => 'Tema';

  @override
  String get themeSystem => 'Sistema';

  @override
  String get themeLight => 'Claro';

  @override
  String get themeDark => 'Oscuro';

  @override
  String get followRequestsTitle => 'Solicitudes de seguimiento';

  @override
  String get noRequests => 'No hay solicitudes pendientes';

  @override
  String requestsCountLabel(int count) {
    return 'Solicitudes · $count';
  }

  @override
  String get acceptButton => 'Aceptar';

  @override
  String get rejectButton => 'Rechazar';

  @override
  String followersTabLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count seguidores',
      zero: 'Seguidores',
    );
    return '$_temp0';
  }

  @override
  String followingTabLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Siguiendo a $count',
      zero: 'Siguiendo',
    );
    return '$_temp0';
  }

  @override
  String followRequestsSectionLabel(int count) {
    return 'Solicitudes de seguimiento · $count';
  }

  @override
  String get allFollowersSection => 'Todos los seguidores';

  @override
  String get noFollowersYet => 'Aún no tienes seguidores.';

  @override
  String get notFollowingAnyone => 'Aún no sigues a nadie.';

  @override
  String get peopleYouFollow => 'Personas que sigues';

  @override
  String get confirmButton => 'Confirmar';

  @override
  String get searchPeoplePlaceholder => 'Buscar personas…';

  @override
  String get searchForPeople => 'Busca personas a las que seguir';

  @override
  String get noUsersFound => 'No se encontraron usuarios.';

  @override
  String searchResultsCount(int count) {
    return 'Resultados · $count';
  }

  @override
  String followerCountLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count seguidores',
      one: '$count seguidor',
    );
    return '$_temp0';
  }

  @override
  String get searchUsersHelp =>
      'Encuentra personas por su @usuario o por su nombre visible. Toca un resultado para ver su perfil.';

  @override
  String get myItineraries => 'Mis itinerarios';

  @override
  String get noItinerariesYet => 'Aún no hay itinerarios.';

  @override
  String get tapToCreateFirst => 'Toca + para crear tu primer viaje.';

  @override
  String get itinerariesScopeAll => 'Todos';

  @override
  String get itinerariesScopeMine => 'Míos';

  @override
  String get itinerariesScopeShared => 'Compartidos';

  @override
  String get sharedItinerariesEmpty => 'No hay viajes compartidos contigo.';

  @override
  String get sharedItinerariesEmptyHint =>
      'Cuando alguien te añade como editor, su viaje aparece aquí.';

  @override
  String get editorBadgeLabel => 'Editor';

  @override
  String get deleteItineraryTitle => '¿Eliminar este itinerario?';

  @override
  String get deleteItineraryMessage =>
      'Se destruirán permanentemente todas las paradas, anotaciones, segmentos, valoraciones y enlaces compartidos. Esto no se puede deshacer.';

  @override
  String get deleteItineraryButton => 'Eliminar itinerario';

  @override
  String get newItinerary => 'Nuevo itinerario';

  @override
  String get editItinerary => 'Editar itinerario';

  @override
  String get coverImageLabel => 'Imagen de portada';

  @override
  String get coverImageHelp =>
      'Una imagen de 1200×630 que se muestra en la tarjeta del itinerario y en las vistas previas de enlaces. Arrastra dentro del recuadro para reposicionar.';

  @override
  String get itineraryTitleLabel => 'Título *';

  @override
  String get itineraryTitleHint => 'p. ej. 10 días en Kioto y Osaka';

  @override
  String get itineraryTitleHelp =>
      'Un nombre corto y claro para este viaje. Se muestra en la tarjeta del itinerario y en las vistas previas al compartir.';

  @override
  String get itineraryTitleRequired => 'El título es obligatorio';

  @override
  String get descriptionLabel => 'Descripción';

  @override
  String get descriptionHelp =>
      'Opcional. Un resumen del viaje. Usa la barra de herramientas para poner el texto en negrita o cursiva, añadir títulos y crear listas con viñetas o numeradas. Cambia a la pestaña Vista previa para ver cómo lo verán los lectores.';

  @override
  String get addDescriptionLabel => 'Añade una descripción';

  @override
  String get currencyLabel => 'Moneda';

  @override
  String get currencyHelp =>
      'Moneda predeterminada para todos los costes de paradas y de transporte en este itinerario.';

  @override
  String get visibilityLabel => 'Visibilidad';

  @override
  String get visibilityHelp =>
      'Público: cualquiera puede verlo. Seguidores: solo quienes te siguen. Restringido: solo los usuarios que añadas a la lista. Solo yo: privado para ti.';

  @override
  String get visibilityPublic => 'Público';

  @override
  String get visibilityFollowers => 'Seguidores';

  @override
  String get visibilityRestricted => 'Restringido';

  @override
  String get visibilityOnlyMe => 'Solo yo';

  @override
  String get formSectionBasics => 'BÁSICOS';

  @override
  String get formLabelCurrency => 'MONEDA';

  @override
  String get formLabelWhoCanSee => '¿QUIÉN PUEDE VER ESTO?';

  @override
  String get formSectionDangerZone => 'ZONA DE PELIGRO';

  @override
  String get formLabelDeleteItinerary => 'ELIMINAR ITINERARIO';

  @override
  String get formDeleteItineraryHint => 'Escribe el título para confirmar';

  @override
  String get currencySearchHint => 'Buscar moneda…';

  @override
  String get bestTimeToVisit => 'Mejor época para viajar';

  @override
  String get addBestTimeToVisit => 'Añadir la mejor época para viajar';

  @override
  String get formLabelBestTime => 'MEJOR ÉPOCA PARA VIAJAR';

  @override
  String get periodNotSet => 'Sin definir';

  @override
  String get periodSectionMonths => 'MEJORES MESES';

  @override
  String get periodSectionWindows => 'PERIODOS';

  @override
  String get periodSectionWeekdays => 'DÍAS DE LA SEMANA';

  @override
  String get periodSectionWhy => '¿POR QUÉ ESTA ÉPOCA?';

  @override
  String get periodMonthsHelp =>
      'Toca cada mes que merezca el viaje. Los meses contiguos forman un solo periodo.';

  @override
  String get periodNoMonthsSelected => 'Aún no has elegido meses';

  @override
  String get periodExactDays => 'Días exactos';

  @override
  String get periodStartsOn => 'Empieza el';

  @override
  String get periodEndsOn => 'Termina el';

  @override
  String get periodWholeMonth => 'Mes completo';

  @override
  String get periodWeekdays => 'Entre semana';

  @override
  String get periodWeekends => 'Fines de semana';

  @override
  String get periodWhyHint =>
      'p. ej. cerezos en flor, clima suave, menos gente';

  @override
  String get periodClear => 'Borrar';

  @override
  String get periodClearConfirmTitle => '¿Borrar la mejor época?';

  @override
  String get periodClearConfirmMessage =>
      'Se eliminarán los meses, los días exactos, los días de la semana y la nota que elegiste.';

  @override
  String currenciesLoadFailed(String error) {
    return 'No se pudieron cargar las monedas: $error';
  }

  @override
  String get deleteItineraryFormTitle => 'Eliminar itinerario';

  @override
  String deleteItineraryFormMessage(String title) {
    return 'Esto eliminará permanentemente \"$title\" y todas sus paradas. Escribe el título para confirmar.';
  }

  @override
  String get followButton => 'Seguir';

  @override
  String get followingButton => 'Siguiendo';

  @override
  String get requestedButton => 'Solicitado';

  @override
  String unfollowTitle(String username) {
    return '¿Dejar de seguir a @$username?';
  }

  @override
  String get unfollowMessage =>
      'Perderás el acceso a los viajes que esa persona comparte con sus seguidores.';

  @override
  String get unfollowConfirm => 'Dejar de seguir';

  @override
  String get unfollowKeep => 'Mantener';

  @override
  String unfollowedSnackbar(String username) {
    return 'Dejaste de seguir a @$username';
  }

  @override
  String get cancelRequestTitle => '¿Cancelar solicitud?';

  @override
  String cancelRequestMessage(String username) {
    return '¿Cancelar tu solicitud de seguimiento a @$username?';
  }

  @override
  String get cancelRequestConfirm => 'Cancelar solicitud';

  @override
  String get cancelRequestKeep => 'Mantener';

  @override
  String get declineRequestTitle => '¿Rechazar solicitud?';

  @override
  String declineRequestMessage(String username) {
    return '¿Rechazar la solicitud de seguimiento de @$username? Esta persona podrá enviar una nueva más tarde.';
  }

  @override
  String get declineRequestConfirm => 'Rechazar';

  @override
  String get removeFollower => 'Quitar seguidor';

  @override
  String get removeFollowerButton => 'Quitar';

  @override
  String removeFollowerTitle(String username) {
    return '¿Quitar a @$username de tus seguidores?';
  }

  @override
  String get removeFollowerMessagePrivate =>
      'No se le informará. Perderá el acceso a los viajes que compartes con tus seguidores y tendría que enviar una nueva solicitud para volver a seguirte.';

  @override
  String get removeFollowerMessagePublic =>
      'No se le informará. Perderá el acceso a los viajes que compartes con tus seguidores, pero podrá volver a seguirte: bloquea a esa persona para impedirlo.';

  @override
  String removeFollowerSemantics(String username) {
    return 'Quitar a @$username de tus seguidores';
  }

  @override
  String removedFollowerSnackbar(String username) {
    return 'Has quitado a @$username de tus seguidores.';
  }

  @override
  String unfollowSemantics(String username) {
    return 'Dejar de seguir a @$username';
  }

  @override
  String get undoButton => 'DESHACER';

  @override
  String couldNotUndo(String error) {
    return 'No se pudo deshacer: $error';
  }

  @override
  String get errorNoInternet =>
      'Sin conexión a internet. Comprueba tu red e inténtalo de nuevo.';

  @override
  String get errorGenericRetry => 'Se produjo un error. Inténtalo de nuevo.';

  @override
  String get errorGeneric => 'Se produjo un error.';

  @override
  String get fieldHelpTooltip => '¿Qué es esto?';

  @override
  String typeToConfirmInstruction(String text) {
    return 'Escribe \"$text\" para confirmar:';
  }

  @override
  String get daysLabel => 'd';

  @override
  String get noneOption => 'Ninguno';

  @override
  String get discardButton => 'Descartar';

  @override
  String get discardChangesTitle => '¿Descartar cambios?';

  @override
  String get discardChangesMessage => 'Tus cambios no se guardarán.';

  @override
  String get keepEditingButton => 'Seguir editando';

  @override
  String get orderSavedMessage => 'Orden guardado';

  @override
  String get segmentSelectBothStops =>
      'Selecciona una parada de origen y una de destino.';

  @override
  String get segmentStopsMustDiffer =>
      'Las paradas de origen y destino deben ser distintas.';

  @override
  String get segmentAddLegFirst => 'Añade al menos un tramo antes de guardar.';

  @override
  String get segmentAlreadyExistsTitle => 'El segmento ya existe';

  @override
  String get segmentAlreadyExistsMessage =>
      'Ya hay un segmento que conecta estas dos paradas. ¿Qué quieres hacer?';

  @override
  String get segmentJoin => 'Unir';

  @override
  String get segmentReplace => 'Reemplazar';

  @override
  String get segmentFromStopLabel => 'Parada de origen';

  @override
  String get segmentToStopLabel => 'Parada de destino';

  @override
  String get visibilityScreenTitle => '¿Quién puede ver esto?';

  @override
  String get visibilityAddPerson => 'Añadir persona';

  @override
  String get visibilitySearchByUsername => 'Buscar por nombre de usuario…';

  @override
  String get couldNotLoadRatings => 'No se pudieron cargar las valoraciones';

  @override
  String get stopNotFound => 'Parada no encontrada.';

  @override
  String get mapPickLocationTitle => 'Elegir ubicación';

  @override
  String get mapConfirmLocation => 'Confirmar ubicación';

  @override
  String get stopCostHint => 'p. ej. 20';

  @override
  String get ratingsTitle => 'Valoraciones';

  @override
  String get noRatingsYet => 'Aún no hay valoraciones';

  @override
  String get ratingsOverallLabel => 'GENERAL';

  @override
  String get rateThisTrip => 'Valora este viaje';

  @override
  String get editYourItinerary => 'Edita tu itinerario';

  @override
  String get deletedUser => 'Usuario eliminado';

  @override
  String get annotationContentHint => '¿Qué deberían saber los viajeros?';

  @override
  String get countryPickerTitle => 'Seleccionar país';

  @override
  String get countrySearchHint => 'Buscar países…';

  @override
  String get countryNoneClear => 'Ninguno / Borrar';

  @override
  String get languageSearchHint => 'Buscar idiomas…';

  @override
  String get coverChangeButton => 'Cambiar';

  @override
  String get coverEditCropButton => 'Editar recorte';

  @override
  String get coverAdjustTitle => 'Ajustar foto de portada';

  @override
  String get mdBoldTooltip => 'Negrita';

  @override
  String get mdItalicTooltip => 'Cursiva';

  @override
  String get mdHeading1Tooltip => 'Título 1';

  @override
  String get mdHeading2Tooltip => 'Título 2';

  @override
  String get mdBulletListTooltip => 'Lista con viñetas';

  @override
  String get mdNumberedListTooltip => 'Lista numerada';

  @override
  String get mdEditTab => 'Editar';

  @override
  String get mdPreviewTab => 'Vista previa';

  @override
  String get legCostHint => 'p. ej. 12,50';

  @override
  String get addLegButton => 'Añadir tramo';

  @override
  String get totalLabel => 'Total';

  @override
  String get reorderOrphanTitle => '¿Guardar el nuevo orden?';

  @override
  String reorderOrphanMessage(int count, String segments) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Se eliminarán $count segmentos de transporte porque sus paradas ya no estarán en columnas adyacentes:\n\n$segments',
      one:
          'Se eliminará $count segmento de transporte porque sus paradas ya no estarán en columnas adyacentes:\n\n$segments',
    );
    return '$_temp0';
  }

  @override
  String get loadingLabel => 'Cargando…';

  @override
  String get usernameRequired => 'El nombre de usuario es obligatorio';

  @override
  String get usernameTooShort =>
      'El nombre de usuario debe tener al menos 4 caracteres';

  @override
  String get usernameTooLong =>
      'El nombre de usuario no puede superar los 30 caracteres';

  @override
  String get usernameInvalidFormat =>
      'Solo letras, números, puntos y guiones bajos. Debe empezar por una letra y terminar en letra o número.';

  @override
  String get usernameConsecutiveSpecial =>
      'No puede tener puntos o guiones bajos consecutivos';

  @override
  String get displayNameTooLong =>
      'El nombre visible no puede superar los 50 caracteres';

  @override
  String get verifyEmailTitle => 'Verifica tu correo';

  @override
  String get verifyEmailMessage =>
      'Verifica tu correo para desbloquear la creación de viajes, las valoraciones y seguir a otras personas.';

  @override
  String get verifyEmailButton => 'Verificar con Google';

  @override
  String get emailVerifiedSuccess => 'Correo verificado: ¡todo listo!';

  @override
  String get resendVerificationButton => 'Reenviar correo de verificación';

  @override
  String get verifyEmailGoogleUnverified =>
      'Google no ha verificado esta dirección de correo. Verifícala en tu cuenta de Google e inténtalo de nuevo, o usa el correo de verificación.';

  @override
  String get verificationEmailSent =>
      'Correo de verificación enviado: revisa tu bandeja de entrada.';

  @override
  String get forgotPasswordTitle => 'Restablece tu contraseña';

  @override
  String get forgotPasswordSubtitle =>
      'Introduce el correo de tu cuenta y te enviaremos un enlace para establecer una nueva contraseña.';

  @override
  String get forgotPasswordEmailLabel => 'Correo';

  @override
  String get forgotPasswordSubmit => 'Enviar enlace de restablecimiento';

  @override
  String get forgotPasswordSentTitle => 'Revisa tu correo';

  @override
  String get forgotPasswordSentBody =>
      'Si existe una cuenta con ese correo, te hemos enviado un enlace para restablecer la contraseña. Revisa tu bandeja de entrada y la carpeta de spam. Enviamos como máximo dos enlaces por hora y cinco al día.';

  @override
  String get changePasswordTitle => 'Cambiar contraseña';

  @override
  String get changePasswordSubtitle =>
      'Introduce tu contraseña actual y elige una nueva. Al cambiarla, se cerrará la sesión en todos los demás dispositivos.';

  @override
  String get changePasswordCurrentLabel => 'Contraseña actual';

  @override
  String get changePasswordNewLabel => 'Nueva contraseña';

  @override
  String get changePasswordConfirmLabel => 'Confirmar nueva contraseña';

  @override
  String get changePasswordMismatch => 'Las contraseñas no coinciden.';

  @override
  String get changePasswordSameAsOld =>
      'La nueva contraseña debe ser distinta de la actual.';

  @override
  String get changePasswordSubmit => 'Cambiar contraseña';

  @override
  String get changePasswordConfirmMessage =>
      'Esto cerrará tu sesión en todos los demás dispositivos. ¿Continuar?';

  @override
  String get changePasswordSuccess =>
      'Contraseña cambiada. Se cerró la sesión en los demás dispositivos.';

  @override
  String get backToSignIn => 'Volver a iniciar sesión';

  @override
  String get speaksLabel => 'Habla';

  @override
  String get removeButton => 'Quitar';

  @override
  String get doneTooltip => 'Listo';

  @override
  String get addButton => 'Añadir';

  @override
  String get deleteButton => 'Eliminar';

  @override
  String get deleteAccountTitle => 'Eliminar cuenta';

  @override
  String get deleteAccountConfirmTitle => '¿Eliminar tu cuenta?';

  @override
  String get deleteAccountConfirmMessage =>
      'Tu cuenta, itinerarios, seguidos y valoraciones se anonimizarán o eliminarán según nuestra política de privacidad. Se cerrará tu sesión de inmediato. Esto no se puede deshacer.';

  @override
  String get deleteAccountRequiredText => 'ELIMINAR MI CUENTA';

  @override
  String get deleteAccountConfirmLabel => 'Eliminar mi cuenta';

  @override
  String get deleteAccountPasswordError =>
      'Contraseña incorrecta. Inténtalo de nuevo.';

  @override
  String get deleteAccountGenericError => 'Algo salió mal. Inténtalo de nuevo.';

  @override
  String get deleteAccountCannotUndo => 'Esto no se puede deshacer';

  @override
  String get deleteAccountWillRemove =>
      'Eliminar tu cuenta borrará permanentemente:';

  @override
  String get deleteAccountBullet1 => 'Tu perfil y todos tus datos personales';

  @override
  String get deleteAccountBullet2 => 'Todos tus itinerarios y paradas';

  @override
  String get deleteAccountBullet3 => 'Tus relaciones de seguimiento';

  @override
  String get deleteAccountNote =>
      'Las valoraciones que diste a otros itinerarios se conservarán de forma anónima como datos de la comunidad.';

  @override
  String get deleteAccountEnterPassword =>
      'Introduce tu contraseña para confirmar';

  @override
  String get deleteAccountEnterPasswordError =>
      'Introduce tu contraseña para continuar.';

  @override
  String get deleteAccountPasswordLabel => 'Contraseña';

  @override
  String get deleteAccountPasswordHelpTitle => 'Confirmar contraseña';

  @override
  String get deleteAccountPasswordHelpMessage =>
      'Vuelve a introducir tu contraseña para confirmar la eliminación. La eliminación de la cuenta es permanente y no se puede deshacer.';

  @override
  String get deleteAccountButton => 'Eliminar mi cuenta';

  @override
  String get deleteAccountGoogleExplain =>
      'Esta cuenta usa el inicio de sesión con Google. Vuelve a autenticarte con Google para confirmar la eliminación.';

  @override
  String get deleteAccountGoogleButton => 'Continuar con Google';

  @override
  String get deleteAccountOrDivider => 'O';

  @override
  String get deleteAccountGoogleAlternative =>
      '¿Prefieres Google? Vuelve a autenticarte con Google en su lugar.';

  @override
  String get deleteAnnotationTitle => '¿Eliminar anotación?';

  @override
  String get deleteAnnotationMessage =>
      'Esto eliminará permanentemente esta anotación del itinerario.';

  @override
  String get deleteAnnotationStopMessage =>
      'Esta anotación se eliminará permanentemente.';

  @override
  String get removeTransitTitle => '¿Quitar el transporte entre paradas?';

  @override
  String get removeTransitMessage =>
      'Se borrará la conexión entre estas dos paradas. Puedes añadir una nueva más tarde.';

  @override
  String get shareTooltip => 'Compartir';

  @override
  String get shareCopyLink => 'Copiar enlace';

  @override
  String get shareLinkCopied => 'Enlace copiado';

  @override
  String get shareVia => 'Compartir con…';

  @override
  String get editDetailsTooltip => 'Editar detalles e imagen';

  @override
  String get descriptionSection => 'Descripción';

  @override
  String get annotationsSection => 'Anotaciones';

  @override
  String get addAnnotationButton => 'Añadir anotación';

  @override
  String get noAnnotationsYet => 'Aún no hay anotaciones.';

  @override
  String get stopsList => 'Lista de paradas';

  @override
  String get editStopsButton => 'Editar paradas';

  @override
  String get arrangeStops => 'Organizar paradas';

  @override
  String get arrangeHint =>
      'Arrastra o toca una parada y elige dónde va: entre dos columnas para tener su propia columna, o sobre una columna como alternativa. Arrastra un número para mover toda su columna.';

  @override
  String arrangeMovingStop(String name) {
    return 'Moviendo $name: toca dónde va';
  }

  @override
  String arrangeMovingTrack(int number) {
    return 'Moviendo la columna $number: toca dónde va';
  }

  @override
  String get arrangeNewTrackHere => 'Nueva columna aquí';

  @override
  String get arrangeAddAsAlternative => 'Añadir como alternativa';

  @override
  String arrangeMoveStop(String name) {
    return 'Mover $name';
  }

  @override
  String arrangeMoveTrack(int number) {
    return 'Mover la columna $number';
  }

  @override
  String get orderByDistance => 'Ordenar por distancia';

  @override
  String get orderByDistanceWorking => 'Calculando un orden…';

  @override
  String orderByDistanceStartsAt(String name) {
    return 'Empieza en $name, que sigue siendo la primera.';
  }

  @override
  String orderByDistanceEndsAt(String name) {
    return 'Termina en $name, que sigue siendo la última.';
  }

  @override
  String get orderByDistanceStartTitle => '¿Dónde debe empezar el itinerario?';

  @override
  String orderByDistanceStartAtFirst(String name) {
    return 'En $name';
  }

  @override
  String get orderByDistanceStartAtFirstHint =>
      'Sigue siendo la primera parada';

  @override
  String get orderByDistanceStartAnywhere => 'Donde mejor encaje';

  @override
  String orderByDistanceWouldStartAt(String name) {
    return 'Empezaría en $name';
  }

  @override
  String get orderByDistanceEndTitle => '¿Dónde debe terminar el itinerario?';

  @override
  String orderByDistanceEndAtLast(String name) {
    return 'En $name';
  }

  @override
  String get orderByDistanceEndAtLastHint => 'Sigue siendo la última parada';

  @override
  String get orderByDistanceEndAnywhere => 'Donde mejor encaje';

  @override
  String orderByDistanceWouldEndAt(String name) {
    return 'Terminaría en $name';
  }

  @override
  String get orderByDistanceLegsTitle => 'Segmentos de transporte';

  @override
  String get orderByDistanceKeepLegs => 'Mantener juntas las paradas enlazadas';

  @override
  String get orderByDistanceKeepLegsHint =>
      'No se elimina ningún segmento de transporte';

  @override
  String get orderByDistanceBreakLegs =>
      'Eliminar segmentos de transporte para un orden mejor';

  @override
  String get orderByDistanceNoChange =>
      'Con estas opciones, el orden se queda como está.';

  @override
  String get orderByDistanceSuggest => 'Sugerir';

  @override
  String get orderByDistanceAlreadyInOrder =>
      'Las columnas ya están ordenadas por distancia.';

  @override
  String orderByDistanceTooFewLocated(int located, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      located,
      locale: localeName,
      other:
          'Solo $located de $total columnas tienen una ubicación guardada, así que no se pueden ordenar por distancia.',
      one:
          'Solo 1 de $total columnas tiene una ubicación guardada, así que no se pueden ordenar por distancia.',
      zero:
          'Ninguna de las $total columnas tiene una ubicación guardada, así que no se pueden ordenar por distancia.',
    );
    return '$_temp0';
  }

  @override
  String get suggestedOrderTitle => 'Orden sugerido';

  @override
  String suggestedOrderMoved(int moved, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      moved,
      locale: localeName,
      other: '$moved de $total columnas cambian de lugar',
      one: '1 de $total columnas cambia de lugar',
    );
    return '$_temp0';
  }

  @override
  String suggestedOrderUnmeasured(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count columnas no tienen ubicación guardada y se quedan después de la columna anterior.',
      one:
          '1 columna no tiene ubicación guardada y se queda después de la columna anterior.',
    );
    return '$_temp0';
  }

  @override
  String arrangeWasNumber(int number) {
    return 'antes $number';
  }

  @override
  String get addStopTooltip => 'Añadir parada';

  @override
  String get mapSection => 'Mapa';

  @override
  String get openInMaps => 'Abrir en mapas';

  @override
  String get otherMapsApp => 'Otra app de mapas';

  @override
  String get openRouteInMaps => 'Abrir ruta en Google Maps';

  @override
  String routeTruncated(int count) {
    return 'Google Maps solo puede mostrar las primeras $count paradas';
  }

  @override
  String get routeFromMyLocation => 'Desde mi ubicación';

  @override
  String get routeFromMyLocationHint =>
      'Indicaciones desde donde estás, por las paradas del itinerario';

  @override
  String get routeFromFirstStop => 'Desde la primera parada';

  @override
  String get routeFromFirstStopHint =>
      'Solo el itinerario, de su primera parada a la última';

  @override
  String get openStreetMapContributors => 'Colaboradores de OpenStreetMap';

  @override
  String get poweredByOSM => 'Con tecnología de OpenStreetMap';

  @override
  String get noStopsYetTapPlus => 'Aún no hay paradas. Toca + para añadir una.';

  @override
  String get communityRating => 'Comunidad';

  @override
  String ratingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count valoraciones',
      one: '1 valoración',
    );
    return '$_temp0';
  }

  @override
  String get yourRating => 'Tu valoración';

  @override
  String get rateIt => 'Valorar';

  @override
  String deleteOrphanSegmentsTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '¿Eliminar segmentos de transporte?',
      one: '¿Eliminar segmento de transporte?',
    );
    return '$_temp0';
  }

  @override
  String deleteOrphanSegmentsMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Hay $count segmentos de transporte que conectan estas dos paradas. Añadir una parada entre ellas los ocultará porque las paradas ya no serán adyacentes. ¿Eliminar los segmentos y continuar?',
      one:
          'Hay 1 segmento de transporte que conecta estas dos paradas. Añadir una parada entre ellas lo ocultará porque las paradas ya no serán adyacentes. ¿Eliminar el segmento y continuar?',
    );
    return '$_temp0';
  }

  @override
  String get deleteAndContinue => 'Eliminar y continuar';

  @override
  String get notSet => 'Sin definir';

  @override
  String get stopDetailsView => 'Detalles de la parada';

  @override
  String get editStopTitle => 'Editar parada';

  @override
  String get addStopTitle => 'Añadir parada';

  @override
  String get editStopTooltip => 'Editar parada';

  @override
  String get duplicateStopTitle => 'Parada duplicada';

  @override
  String duplicateStopMessage(String name) {
    return '$name ya está en este itinerario. ¿Añadirlo de nuevo de todos modos?';
  }

  @override
  String get addAnyway => 'Añadir de todos modos';

  @override
  String get itineraryUpdatedTitle => 'Itinerario actualizado en otro lugar';

  @override
  String get itineraryUpdatedMessage =>
      'Este itinerario se editó desde otro dispositivo. Vuelve atrás y recarga para ver la última versión.';

  @override
  String get goBack => 'Volver';

  @override
  String get deleteStopTitle => '¿Eliminar esta parada?';

  @override
  String get deleteStopMessage =>
      'Esto eliminará la parada, sus anotaciones y los segmentos de transporte conectados a ella. Esto no se puede deshacer.';

  @override
  String get viewOnlyTitle => 'Solo lectura';

  @override
  String get viewOnlyMessage => 'Toca el botón Editar para hacer cambios.';

  @override
  String get searchForPlaceLabel => 'Buscar un lugar';

  @override
  String get searchAPlaceHelpTitle => 'Buscar un lugar';

  @override
  String get searchAPlaceHelpMessage =>
      'Escribe el nombre de un lugar, restaurante o monumento y pulsa Buscar. Elige un resultado para completar la dirección y las coordenadas de abajo — y el nombre, si no lo has escrito.';

  @override
  String get searchPlaceHintText => 'p. ej. Torre Eiffel, París';

  @override
  String get stopDetailsSectionLabel => 'Detalles de la parada';

  @override
  String get placeNameLabel => 'Nombre del lugar';

  @override
  String get placeNameHelp =>
      'Nombre del lugar, restaurante, monumento o parada.';

  @override
  String get placeNameRequired => 'El nombre del lugar es obligatorio';

  @override
  String get addressLabel => 'Dirección';

  @override
  String get addressHelp =>
      'Dirección de la calle o descripción de la zona. Opcional.';

  @override
  String get mapLinkLabel => 'Enlace de Google Maps';

  @override
  String get mapLinkHint => 'Pega un enlace de Google Maps';

  @override
  String get mapLinkInvalid => 'Introduce un enlace de Google Maps válido';

  @override
  String get mapLinkPaste => 'Pegar';

  @override
  String get mapLinkClear => 'Borrar';

  @override
  String get locationModeCoordinates => 'Coordenadas';

  @override
  String get locationModeGoogleMaps => 'Google Maps';

  @override
  String get linkPreviewOpensInMaps => 'Se abre en Google Maps';

  @override
  String get linkPreviewLoading => 'Cargando vista previa…';

  @override
  String get linkPreviewTitleCopied => 'Título copiado';

  @override
  String get linkPreviewMapMobileOnly =>
      'Vista previa del mapa disponible en la app móvil';

  @override
  String get googleMapsSearchHelpTitle => 'Buscar en Google Maps';

  @override
  String get googleMapsSearchHelpMessage =>
      'Ntripi busca primero en OpenStreetMap. Si el lugar no está, busca en Google Maps. De un lugar de Google, Ntripi guarda solo su identificador de Google y tus palabras de búsqueda, así que escribe tú el nombre de la parada.';

  @override
  String get placeSearchButton => 'Buscar';

  @override
  String get placeSearchNoResults =>
      'No se encontraron lugares en OpenStreetMap.';

  @override
  String get searchOnGoogleMaps => 'Buscar en Google Maps';

  @override
  String get googleMapsPlaceLabel => 'Lugar de Google Maps';

  @override
  String googlePlaceSearchedAs(String query) {
    return 'Buscado: «$query»';
  }

  @override
  String get googlePlaceChange => 'Cambiar';

  @override
  String get googlePlaceMissing =>
      'Google ya no encuentra este lugar. Vuelve a buscarlo.';

  @override
  String get googlePlaceSearchAgain => 'Buscar de nuevo';

  @override
  String get mapLinkShortLinkHint =>
      'Un enlace corto no puede aparecer en el mapa del itinerario. Busca el lugar arriba para ponerlo en él.';

  @override
  String get placeCreditOpenStreetMap =>
      'Datos del lugar © colaboradores de OpenStreetMap';

  @override
  String tripMapStopsNotShown(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count paradas no están en el mapa',
      one: '1 parada no está en el mapa',
    );
    return '$_temp0';
  }

  @override
  String get tripMapEmpty => 'Aún no hay paradas en el mapa';

  @override
  String get coordinatesHelp =>
      'La ubicación en el mapa de esta parada. Toca \"Elegir en el mapa\" para establecerla o ajustarla.';

  @override
  String get pickOnMap => 'Elegir en el mapa';

  @override
  String get placeTypeLabel => 'Tipo de lugar';

  @override
  String get placeTypeHelp =>
      'Qué tipo de lugar es (p. ej. comer y beber, dormir, lugar de interés). Se usa para filtrar y para el icono del mapa.';

  @override
  String get selectPlaceType => 'Seleccionar tipo de lugar';

  @override
  String get placeTypeEatDrink => 'Comer y beber';

  @override
  String get placeTypeSleep => 'Dormir';

  @override
  String get placeTypePray => 'Rezar';

  @override
  String get placeTypeLearnSee => 'Aprender y ver';

  @override
  String get placeTypeBuy => 'Comprar';

  @override
  String get placeTypePlayWatch => 'Jugar y ver';

  @override
  String get placeTypeNature => 'Naturaleza';

  @override
  String get placeTypeTransport => 'Transporte';

  @override
  String get placeTypeHealBathe => 'Salud y baño';

  @override
  String get placeTypeEntertainment => 'Entretenimiento';

  @override
  String get placeTypeSight => 'Lugar de interés';

  @override
  String get placeTypeHintEatDrink =>
      'café, restaurante, bar, panadería, food truck';

  @override
  String get placeTypeHintSleep => 'hotel, hostal, camping, posada, refugio';

  @override
  String get placeTypeHintPray =>
      'iglesia, mezquita, templo, sinagoga, santuario';

  @override
  String get placeTypeHintLearnSee =>
      'museo, galería, biblioteca, acuario, observatorio';

  @override
  String get placeTypeHintBuy =>
      'tienda, mercado, centro comercial, boutique, puesto';

  @override
  String get placeTypeHintPlayWatch =>
      'estadio, gimnasio, pabellón, cancha, bolera';

  @override
  String get placeTypeHintNature => 'playa, parque, bosque, montaña, cascada';

  @override
  String get placeTypeHintTransport =>
      'aeropuerto, estación de tren, parada de autobús, terminal de ferry';

  @override
  String get placeTypeHintHealBathe =>
      'spa, aguas termales, piscina, sauna, casa de baños';

  @override
  String get placeTypeHintEntertainment =>
      'teatro, cine, sala de conciertos, discoteca';

  @override
  String get placeTypeHintSight => 'monumento, mirador, castillo, plaza, ruina';

  @override
  String get recommendedTimeLabel => 'Tiempo recomendado de estancia';

  @override
  String get timeToSpendHelp =>
      'Aproximadamente cuánto tiempo esperas quedarte aquí. Toca para establecer días, horas y minutos.';

  @override
  String get stopIsFree => 'Esta parada es gratuita';

  @override
  String get freeHelp => 'Actívalo si visitar este lugar no cuesta nada.';

  @override
  String get costLabel => 'Coste';

  @override
  String get costHelp =>
      'Coste aproximado por persona, en la moneda del itinerario.';

  @override
  String get enterValidNumber => 'Introduce un número válido';

  @override
  String get thoughtsLabel => 'Impresiones';

  @override
  String get thoughtsHelp =>
      'Tu opinión personal sobre esta parada: qué esperar, qué te encantó, qué saltarte, consejos de horarios. Usa la barra de herramientas para añadir negrita, cursiva, títulos o listas con viñetas.';

  @override
  String get annotationsLabel => 'Anotaciones';

  @override
  String get annotationsHelp =>
      'Notas breves etiquetadas (consejo, precaución, evitar, información) asociadas a esta parada. Útiles para advertencias o consejos.';

  @override
  String get saveChangesButton => 'Guardar cambios';

  @override
  String get addStopButton => 'Añadir parada';

  @override
  String get deleteStopButton => 'Eliminar parada';

  @override
  String get timeToSpendModalTitle => 'Tiempo de estancia';

  @override
  String get editTransitTitle => 'Editar transporte';

  @override
  String get addTransitTitle => 'Añadir transporte';

  @override
  String get updateTransitButton => 'Actualizar transporte';

  @override
  String get transportModeLabel => 'Modo';

  @override
  String get transportModeHelp =>
      'Cómo viajas en este tramo (a pie, autobús, tren, ferry, etc.). Algunos modos muestran campos adicionales para línea y dirección.';

  @override
  String get transitLineLabel => 'Línea (opcional)';

  @override
  String get transitLineHelp =>
      'Opcional. El número o nombre de la línea (p. ej. \"Bus 42\", \"M1\").';

  @override
  String get transitDirectionLabel => 'Dirección (opcional)';

  @override
  String get transitDirectionHelp =>
      'Opcional. Hacia dónde va la línea (p. ej. \"Sentido norte\", \"Châtelet\").';

  @override
  String get durationLabel => 'Duración';

  @override
  String get durationHelp => 'Cuánto dura este tramo, en horas y minutos.';

  @override
  String get legCostHelp =>
      'Coste aproximado en la moneda del itinerario. Desactivado cuando \"Gratis\" está activado.';

  @override
  String get hoursLabel => 'h';

  @override
  String get minutesLabel => 'min';

  @override
  String get freeLegLabel => 'Gratis';

  @override
  String get freeLegHelp =>
      'Actívalo si este tramo no cuesta nada (a pie, transbordo incluido, etc.).';

  @override
  String get legThoughtsLabel => 'Impresiones (opcional)';

  @override
  String get legThoughtsHelp =>
      'Opcional. Cualquier cosa útil que saber sobre este tramo: consejos de reserva, instrucciones de transbordo, dónde sentarse, sorpresas en el precio del billete.';

  @override
  String get annotationTypeLabel => 'Tipo';

  @override
  String get annotationTypeHelp =>
      'Consejo: una recomendación útil. Precaución: ten cuidado. Evitar: no vayas. Información: una nota neutral.';

  @override
  String get annotationAdvice => 'Consejo';

  @override
  String get annotationCaution => 'Precaución';

  @override
  String get annotationAvoid => 'Evitar';

  @override
  String get annotationInfo => 'Información';

  @override
  String get annotationContentLabel => 'Contenido *';

  @override
  String get annotationContentHelp =>
      'Describe tu consejo, precaución, advertencia o nota en una o dos frases.';

  @override
  String get annotationContentRequired => 'El contenido es obligatorio';

  @override
  String get editAnnotationTitle => 'Editar anotación';

  @override
  String get addAnnotationDialogTitle => 'Añadir anotación';

  @override
  String get saveButton => 'Guardar';

  @override
  String get itineraryChangedElsewhere =>
      'El itinerario cambió en otro lugar: cierra y vuelve a abrir para ver el orden más reciente.';

  @override
  String moveStopFull(int max) {
    return 'Llena $max/$max';
  }

  @override
  String get removeRatingTitle => '¿Quitar tu valoración?';

  @override
  String get removeRatingMessage =>
      'Tu valoración se eliminará y la media se actualizará para todos los que vean este itinerario.';

  @override
  String get rateItineraryTitle => 'Valorar este itinerario';

  @override
  String get overallRatingLabel => 'General *';

  @override
  String get overallRatingHelp =>
      'Obligatorio. Tu valoración general de este itinerario, de 1 a 5 estrellas.';

  @override
  String get ratingThanksMessage =>
      '¡Gracias! Tu valoración ayuda a los demás.';

  @override
  String get yourImpressionLabel => 'Tu impresión (opcional)';

  @override
  String get yourImpressionHelp =>
      'Opcional. Comparte lo que destacó: lo mejor, lo que lamentaste, a quién se lo recomendarías. Usa la barra de herramientas para añadir negrita, cursiva, títulos o listas con viñetas.';

  @override
  String get removeMyRatingTooltip => 'Quitar mi valoración';

  @override
  String get wantToShareMore => '¿Quieres compartir más? (opcional)';

  @override
  String get safetyLabel => 'Seguridad';

  @override
  String get safetyHelp =>
      'Opcional. Qué tan seguro te sentiste durante este viaje.';

  @override
  String get experienceLabel => 'Experiencia';

  @override
  String get experienceHelp =>
      'Opcional. Qué tan agradable y memorable fue el viaje.';

  @override
  String get accessibilityLabel => 'Accesibilidad';

  @override
  String get accessibilityHelp =>
      'Opcional. Qué tan accesible es el itinerario (movilidad, idioma, señalización).';

  @override
  String get familyFriendlyLabel => 'Apto para familias';

  @override
  String get familyFriendlyHelp =>
      'Opcional. Qué tan adecuado es el viaje para familias con niños.';

  @override
  String get crowdednessLabel => 'Sin aglomeraciones';

  @override
  String get crowdednessHelp =>
      'Opcional. Qué tan poco concurrido y espacioso se sintió: 5 = agradablemente tranquilo, 1 = abarrotado.';

  @override
  String get showOptionalFields => 'Mostrar campos opcionales';

  @override
  String get hideOptionalFields => 'Ocultar campos opcionales';

  @override
  String get transportModeWalk => 'A pie';

  @override
  String get transportModeBus => 'Autobús';

  @override
  String get transportModeTram => 'Tranvía';

  @override
  String get transportModeMetro => 'Metro';

  @override
  String get transportModeTrain => 'Tren';

  @override
  String get transportModeTaxi => 'Taxi';

  @override
  String get transportModeUber => 'Uber';

  @override
  String get transportModeBike => 'Bici';

  @override
  String get transportModeFerry => 'Ferry';

  @override
  String get transportModeCar => 'Coche';

  @override
  String get transportModeAirplane => 'Avión';

  @override
  String get dimensionOverall => 'General';

  @override
  String get dimensionOverallDesc => 'Impresión general';

  @override
  String get dimensionSafetyDesc =>
      'Qué tan seguro te sentiste en todo momento';

  @override
  String get dimensionExperienceDesc => 'Calidad de la experiencia general';

  @override
  String get dimensionAccessibilityDesc =>
      'Facilidad de acceso para todas las capacidades';

  @override
  String get dimensionFamilyFriendlyDesc => 'Idoneidad para niños y familias';

  @override
  String get dimensionCrowdednessDesc =>
      'Qué tan poco concurrido y espacioso se sintió';

  @override
  String dimensionRatingTitle(String label) {
    return 'Valoración: $label';
  }

  @override
  String noRatingsYetFor(String label) {
    return 'Aún no hay valoraciones para $label';
  }

  @override
  String basedOnRatings(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Basado en $count valoraciones',
      one: 'Basado en $count valoración',
    );
    return '$_temp0';
  }

  @override
  String get ratersLabel => 'Evaluadores';

  @override
  String get annotationAdviceDesc => 'Algo útil o un consejo experto.';

  @override
  String get annotationCautionDesc => 'Presta atención: puede haber sorpresas.';

  @override
  String get annotationAvoidDesc => 'No hagas esto. Ahorra tiempo.';

  @override
  String get annotationInfoDesc => 'Un dato neutral que conviene saber.';

  @override
  String get unknownUser => 'Desconocido';

  @override
  String timeAgoMonths(int count) {
    return 'hace $count meses';
  }

  @override
  String timeAgoDays(int count) {
    return 'hace $count d';
  }

  @override
  String timeAgoHours(int count) {
    return 'hace $count h';
  }

  @override
  String timeAgoMinutes(int count) {
    return 'hace $count min';
  }

  @override
  String get timeJustNow => 'Justo ahora';

  @override
  String get yearsAbbrev => 'a';

  @override
  String get timeLabel => 'Hora';

  @override
  String get transitLabel => 'Transporte';

  @override
  String get noLegsYetTapAdd => 'Aún no hay tramos. Toca ＋ para añadir.';

  @override
  String get segmentNeedsOneLeg =>
      'Un segmento necesita al menos un tramo. Elimina el segmento en su lugar.';

  @override
  String fromStopName(String name) {
    return 'Desde $name';
  }

  @override
  String toStopName(String name) {
    return 'Hasta $name';
  }

  @override
  String get visibilityPublicDesc => 'Cualquiera con el enlace puede verlo.';

  @override
  String get visibilityFollowersDesc => 'Solo las personas que te siguen.';

  @override
  String get visibilityRestrictedDesc => 'Solo las personas que permitas.';

  @override
  String get visibilityOnlyMeDesc => 'Solo tú.';

  @override
  String get saveItineraryFirstAllowlist =>
      'Guarda primero el itinerario y luego gestiona tu lista de permitidos desde la pantalla de edición.';

  @override
  String get allowlistLabel => 'Lista de permitidos';

  @override
  String personCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personas',
      one: '$count persona',
    );
    return '$_temp0';
  }

  @override
  String removedFromAllowlist(String name) {
    return 'Se eliminó a $name de la lista de permitidos';
  }

  @override
  String get addPeople => 'Añadir personas';

  @override
  String get otherOption => 'Otro';

  @override
  String get thisItineraryFallback => 'este itinerario';

  @override
  String get discardReorderMessage => 'Tu nuevo orden no se guardará.';

  @override
  String get unnamedStop => '(sin nombre)';

  @override
  String transitSegmentsWillBeDeleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Se eliminarán $count segmentos de transporte',
      one: 'Se eliminará 1 segmento de transporte',
    );
    return '$_temp0';
  }

  @override
  String andMoreCount(int count) {
    return '… y $count más';
  }

  @override
  String segmentToWillBeDeleted(String name) {
    return '→ $name  —  se eliminará el segmento';
  }

  @override
  String get messageLabel => 'Mensaje';

  @override
  String get annotationKeepShortHint =>
      'Sé breve: menos de 200 caracteres se lee mejor en pantallas pequeñas.';

  @override
  String get transportModeSection => 'Modo de transporte';

  @override
  String get lineDirectionSection => 'Línea y dirección';

  @override
  String get durationCostSection => 'Duración y coste';

  @override
  String get allRatersLabel => 'Todos los evaluadores';

  @override
  String travelersRatedThis(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count viajeros valoraron esto',
      one: '$count viajero valoró esto',
    );
    return '$_temp0';
  }

  @override
  String get byDimensionLabel => 'Por dimensión';

  @override
  String get notEnoughRatings => 'No hay suficientes valoraciones';

  @override
  String get youRatedThis => 'Valoraste esto';

  @override
  String get changeButton => 'Cambiar';

  @override
  String get hideReview => 'Ocultar reseña';

  @override
  String get readReview => 'Leer reseña';

  @override
  String get notesLabel => 'Notas';

  @override
  String get viewLess => 'ver menos';

  @override
  String get viewMore => '... ver más';

  @override
  String get imageTooLarge => 'La imagen es demasiado grande (máx. 10 MB).';

  @override
  String get couldNotLoadImage =>
      'No se pudo cargar la imagen. Prueba con otra.';

  @override
  String imageFormatUnsupported(String format) {
    return 'Las imágenes $format no se pueden abrir aquí. Elige una imagen JPEG, PNG o WebP.';
  }

  @override
  String get imageFormatUnknown =>
      'Este archivo no se puede abrir como imagen. Elige una imagen JPEG, PNG o WebP.';

  @override
  String get pinchToZoomHint =>
      'Pellizca para ampliar · Arrastra para reposicionar';

  @override
  String get rotateImageTooltip => 'Girar 90°';

  @override
  String get addCoverImage => 'Añade una imagen de portada';

  @override
  String get coverOptionalMapFallback =>
      'Opcional: de lo contrario, se usará el mapa.';

  @override
  String get noCoverImage => 'Sin imagen de portada';

  @override
  String get mapTapToPlacePin => 'Toca el mapa para colocar un marcador';

  @override
  String get mapTapToMovePin =>
      'Toca en otro lugar para mover el marcador y luego toca Confirmar';

  @override
  String get mapMyLocation => 'Mi ubicación';

  @override
  String get mapUseMyLocation => 'Usar mi ubicación';

  @override
  String get mapSearchNoResults => 'No se encontraron lugares.';

  @override
  String get mapSearchThisArea => 'Buscar en esta zona';

  @override
  String get mapUnnamedPlace => 'Ubicación sin nombre';

  @override
  String get locationPermissionDenied => 'Permiso de ubicación denegado';

  @override
  String get locationServiceDisabled =>
      'Los servicios de ubicación están desactivados';

  @override
  String get locationUnavailable => 'No se pudo obtener tu ubicación';

  @override
  String get locationOpenSettings => 'Abrir ajustes';

  @override
  String get nothingToPreview => 'Aún no hay nada que previsualizar.';

  @override
  String get rateOverallFirstHint =>
      'Valora tu impresión general. Una vez lo hagas, podrás compartir más.';

  @override
  String get splashTagline =>
      'Descubre y comparte itinerarios de viaje\ncreados por exploradores reales';

  @override
  String get splashMotto => 'Explora el mundo, una ruta a la vez';

  @override
  String get tripsPillLabel => 'viajes';

  @override
  String get stopsPillLabel => 'paradas';

  @override
  String get travelledPillLabel => 'recorrido';

  @override
  String get stopFallbackName => 'Parada';

  @override
  String stopWithNumber(int n) {
    return 'Parada $n';
  }

  @override
  String get undoLabel => 'Deshacer';

  @override
  String get updateYourRating => 'Actualiza tu valoración';

  @override
  String get addParallelStopLabel => '// parada';

  @override
  String get aStopFallback => 'Una parada';

  @override
  String get locationLabel => 'Ubicación';

  @override
  String get noLocationSet => 'Sin ubicación definida';

  @override
  String get latitudeLabel => 'Latitud';

  @override
  String get longitudeLabel => 'Longitud';

  @override
  String get invalidLatitudeError =>
      'La latitud debe ser un número entre -90 y 90';

  @override
  String get invalidLongitudeError =>
      'La longitud debe ser un número entre -180 y 180';

  @override
  String get coordinatesPairRequiredError =>
      'Introduce la latitud y la longitud';

  @override
  String get detailsSection => 'Detalles';

  @override
  String get selectLanguagesTitle => 'Seleccionar idiomas';

  @override
  String get done => 'Listo';

  @override
  String alreadyInItinerary(String name) {
    return '$name ya está en este itinerario.';
  }

  @override
  String stopNumberOfTotal(int n, int total) {
    return 'Parada $n de $total';
  }

  @override
  String shareCaption(String title, String stops, String duration) {
    return 'Mira \"$title\" en Ntripi — $stops, $duration';
  }

  @override
  String shareProfileCaption(String name) {
    return '$name en Ntripi — mira dónde ha estado';
  }

  @override
  String get apiErrorNotAuthenticated => 'No has iniciado sesión.';

  @override
  String get apiErrorAccountDeactivated => 'Tu cuenta ha sido desactivada.';

  @override
  String get apiErrorEmailUnverified =>
      'Verifica tu correo con Google para hacer esto.';

  @override
  String get apiErrorItineraryNotFound => 'Itinerario no encontrado.';

  @override
  String get apiErrorItineraryNotOwner =>
      'No tienes permiso para modificar este itinerario.';

  @override
  String get apiErrorIfMatchRequired =>
      'No se pudo guardar este cambio: recarga e inténtalo de nuevo.';

  @override
  String get apiErrorItineraryStale =>
      'El itinerario fue modificado: recarga la página.';

  @override
  String get apiErrorGoogleTokenInvalid => 'Token de Google no válido.';

  @override
  String get apiErrorGoogleAccountMismatch =>
      'Esa cuenta de Google no coincide con esta. Elige la cuenta con la que te registraste.';

  @override
  String get apiErrorGoogleEmailUnverified =>
      'Ya hay una cuenta de Ntripi con esta dirección de correo, y Google no ha verificado que sea tuya. Inicia sesión con tu contraseña, o verifica la dirección en tu cuenta de Google e inténtalo de nuevo.';

  @override
  String get apiErrorInvalidGrant =>
      'Tu sesión expiró. Inicia sesión de nuevo.';

  @override
  String get apiErrorStopNotFound => 'Parada no encontrada.';

  @override
  String get apiErrorTrackNotFound =>
      'Columna no encontrada o no pertenece a este itinerario.';

  @override
  String get apiErrorSegmentNotFound => 'Segmento de transporte no encontrado.';

  @override
  String get apiErrorLegNotFound => 'Tramo de transporte no encontrado.';

  @override
  String get apiErrorItineraryAccessDenied =>
      'No tienes acceso a este itinerario.';

  @override
  String get apiErrorAllowlistRestrictedOnly =>
      'La lista de permitidos solo se aplica a itinerarios restringidos.';

  @override
  String get apiErrorUserNotFound => 'Usuario no encontrado.';

  @override
  String get apiErrorAllowlistUserExists => 'Este usuario ya tiene acceso.';

  @override
  String get apiErrorAllowlistUserNotFound =>
      'Usuario no encontrado en la lista de permitidos.';

  @override
  String get apiErrorRankCollision =>
      'Conflicto de orden: vuelve a intentarlo.';

  @override
  String get apiErrorAnnotationNotFound => 'Anotación no encontrada.';

  @override
  String get apiErrorRatingNotFound => 'No has valorado este itinerario.';

  @override
  String get apiErrorSegmentAlreadyExists =>
      'Ya hay un segmento que conecta estas dos paradas.';

  @override
  String get apiErrorIncorrectPassword => 'Contraseña incorrecta.';

  @override
  String get apiErrorLoginInvalid => 'Correo/usuario o contraseña incorrectos.';

  @override
  String get apiErrorCannotFollowSelf => 'No puedes seguirte a ti mismo.';

  @override
  String get apiErrorNotFollowing => 'No sigues a este usuario.';

  @override
  String get apiErrorFollowRequestNotFound =>
      'Solicitud de seguimiento no encontrada.';

  @override
  String get apiErrorFollowRequestAlreadyAccepted =>
      'Esta solicitud de seguimiento ya ha sido aceptada.';

  @override
  String get apiErrorCannotRejectRequest =>
      'No puedes rechazar esta solicitud de seguimiento.';

  @override
  String get apiErrorAccountPrivate => 'Esta cuenta es privada.';

  @override
  String get apiErrorTosRequired =>
      'Debes aceptar los Términos del servicio para registrarte.';

  @override
  String get apiErrorUsernameTaken => 'Este nombre de usuario ya está en uso.';

  @override
  String get apiErrorEmailTaken => 'Ya existe una cuenta con este correo.';

  @override
  String get apiErrorEmailUnavailable =>
      'Esta dirección de correo no puede usarse para crear una cuenta.';

  @override
  String get reportItineraryTitle => 'Denunciar este itinerario';

  @override
  String get reportItineraryTooltip => 'Denunciar';

  @override
  String get reportReasonSpam => 'Spam';

  @override
  String get reportReasonNsfw => 'Desnudez o contenido sexual';

  @override
  String get reportReasonViolence => 'Violencia';

  @override
  String get reportReasonHateSpeech => 'Discurso de odio';

  @override
  String get reportReasonHarassment => 'Acoso';

  @override
  String get reportReasonCopyright => 'Infracción de derechos de autor';

  @override
  String get reportReasonOther => 'Otro';

  @override
  String get reportNotesHint => 'Añadir detalles (opcional)';

  @override
  String get reportSubmit => 'Enviar denuncia';

  @override
  String get reportThanks => 'Gracias. Revisaremos esta denuncia.';

  @override
  String get apiErrorReportOwnContent =>
      'No puedes denunciar tu propio contenido.';

  @override
  String get apiErrorReportRateLimited =>
      'Demasiadas denuncias. Inténtalo de nuevo más tarde.';

  @override
  String get apiErrorPlaceSearchRateLimited =>
      'Has usado las búsquedas de Google de esta hora. Inténtalo más tarde o pega un enlace de Google Maps.';

  @override
  String get apiErrorPlaceSearchUnavailable =>
      'La búsqueda de Google no está disponible ahora. Puedes pegar un enlace de Google Maps en su lugar.';

  @override
  String get imageBlockedNsfw =>
      'Esta imagen parece contener contenido no permitido.';

  @override
  String get apiErrorImageModerationRejected =>
      'Esta imagen no se puede subir porque puede contener contenido prohibido.';

  @override
  String get suspendedTitle => 'Tu cuenta está suspendida';

  @override
  String get suspendedMessage =>
      'Un moderador ha suspendido esta cuenta por incumplir nuestras normas de la comunidad. No puedes iniciar sesión mientras la suspensión esté activa.';

  @override
  String get suspendedAppealButton => 'Apelar esta decisión';

  @override
  String get suspendedBackToLogin => 'Volver al inicio de sesión';

  @override
  String get hiddenBannerTitle => 'Ocultado por un moderador';

  @override
  String get hiddenBannerMessage =>
      'Solo tú puedes ver este itinerario. No aparecerá en el feed, en la búsqueda ni en su página para compartir. Puedes apelar desde Estado de la cuenta en los ajustes.';

  @override
  String get hiddenReviewMessage =>
      'Solo tú puedes ver esta reseña. No aparecerá en el itinerario ni contará para su valoración.';

  @override
  String get hiddenProfileMessage =>
      'Solo tú puedes ver tu nombre visible y tu biografía. Los demás ven tu @nombre de usuario en su lugar.';

  @override
  String get accountStatusTitle => 'Estado de la cuenta';

  @override
  String get violationsEmpty => 'No hay acciones de moderación en tu cuenta.';

  @override
  String get violationHidden => 'Oculto';

  @override
  String get violationRemoved => 'Eliminado';

  @override
  String get violationWarned => 'Advertencia';

  @override
  String get violationBanned => 'Suspensión';

  @override
  String get violationOther => 'Acción de moderación';

  @override
  String get violationLifted => 'Levantada';

  @override
  String get appealPending => 'Apelación en revisión';

  @override
  String get appealRejected => 'Apelación rechazada';

  @override
  String get appealRestored => 'Restaurado';

  @override
  String get appealReduced => 'Sanción reducida';

  @override
  String get appealAvailable => 'Puedes apelar';

  @override
  String get appealSubmit => 'Apelar';

  @override
  String get appealSubmitted =>
      'Apelación enviada. Te enviaremos el resultado por correo.';

  @override
  String get appealFormTitle => 'Apelar esta decisión';

  @override
  String get appealFormMessage =>
      'Explica por qué crees que fue un error. Un moderador la revisará.';

  @override
  String get appealReasonLabel => 'Tu explicación';

  @override
  String get appealReasonRequired => 'Explica por qué apelas.';

  @override
  String appealCooldownUntil(String date) {
    return 'Podrás apelar de nuevo después del $date.';
  }

  @override
  String get apiErrorAppealPending =>
      'Ya tienes una apelación pendiente para este elemento.';

  @override
  String get apiErrorAppealCooldown =>
      'Solo puedes volver a apelar este elemento 30 días después de un rechazo.';

  @override
  String get apiErrorAppealTargetNotFound =>
      'Aquí no hay ninguna acción de moderación que apelar.';

  @override
  String get apiErrorTextModerationRejected =>
      'Este texto puede infringir las normas de la comunidad, así que no se guardó. Edítalo e inténtalo de nuevo.';

  @override
  String get apiErrorCannotBlockSelf => 'No puedes bloquearte a ti mismo.';

  @override
  String moderationRejectedBecause(String reason) {
    return 'Este texto no se guardó porque puede contener $reason. Edítalo e inténtalo de nuevo.';
  }

  @override
  String get moderationCategoryMinors => 'contenido que involucra a menores';

  @override
  String get moderationCategorySexual => 'contenido sexual';

  @override
  String get moderationCategoryHate => 'discurso de odio';

  @override
  String get moderationCategoryHarassment => 'acoso';

  @override
  String get moderationCategoryViolence => 'contenido violento';

  @override
  String get moderationCategorySelfHarm => 'contenido sobre autolesiones';

  @override
  String get moderationCategoryIllicit => 'actividad ilegal';

  @override
  String get reportReasonCsam => 'Material de abuso sexual infantil';

  @override
  String get reportReasonSexualContent => 'Desnudez o contenido sexual';

  @override
  String get reportReasonViolenceThreat => 'Violencia o amenazas';

  @override
  String get reportContent => 'Denunciar';

  @override
  String get reportUser => 'Denunciar esta cuenta';

  @override
  String get reportStop => 'Denunciar esta parada';

  @override
  String get reportReview => 'Denunciar esta reseña';

  @override
  String get reportAnnotation => 'Denunciar esta anotación';

  @override
  String get blockUser => 'Bloquear';

  @override
  String get unblockUser => 'Desbloquear';

  @override
  String blockUserTitle(String username) {
    return '¿Bloquear a @$username?';
  }

  @override
  String get blockUserMessage =>
      'No veréis los itinerarios ni los perfiles del otro, y ninguno podrá seguir al otro. No se le informará.';

  @override
  String get blockedUsers => 'Cuentas bloqueadas';

  @override
  String get blockedUsersEmpty => 'No has bloqueado a nadie.';

  @override
  String get profileUnavailableTitle => 'Cuenta no disponible';

  @override
  String get profileUnavailableMessage =>
      'Esta cuenta no existe o ya no está disponible.';

  @override
  String get itineraryNoAccessTitle => 'No puedes abrir este itinerario';

  @override
  String get itineraryNoAccessMessage =>
      'Solo las personas con las que su propietario lo comparte pueden abrirlo. Si quería que lo vieras, pídele que lo comparta contigo.';

  @override
  String get itineraryUnavailableTitle => 'Este itinerario no está disponible';

  @override
  String get itineraryUnavailableMessage =>
      'Puede que se haya eliminado o que el enlace sea incorrecto.';

  @override
  String blockedUserRemoved(String username) {
    return '@$username desbloqueado.';
  }

  @override
  String blockedUserAdded(String username) {
    return '@$username bloqueado.';
  }

  @override
  String get abuseContact => 'Denunciar abuso';

  @override
  String get abuseContactSubtitle => 'Escríbenos sobre contenido dañino';

  @override
  String get communityGuidelines => 'Normas de la comunidad';

  @override
  String get moderationHintTitle => 'Esto podría leerse como ofensivo';

  @override
  String get moderationHintBody =>
      'Puedes publicarlo igualmente: esto es solo un aviso, no un bloqueo.';

  @override
  String get hiddenAppealAction => 'Pedir una revisión';

  @override
  String hiddenBannerReason(String reason) {
    return 'Motivo: $reason';
  }

  @override
  String get bugReportTitle => 'Informar de un problema';

  @override
  String get bugReportHint => '¿Qué ha pasado?';

  @override
  String get bugReportSubmit => 'Enviar informe';

  @override
  String get bugReportThanks => 'Gracias. Lo revisaremos.';

  @override
  String get bugReportAttachmentNotice =>
      'Se adjuntan tu captura de pantalla y los datos del dispositivo.';

  @override
  String get bugReportCategoryCrash => 'La app se bloqueó o se cerró';

  @override
  String get bugReportCategoryVisual => 'Algo se ve mal';

  @override
  String get bugReportCategoryData => 'Información incorrecta o ausente';

  @override
  String get bugReportCategorySlow => 'Demasiado lento';

  @override
  String get bugReportCategoryOther => 'Otra cosa';

  @override
  String get bugReportNavigate => 'Navegar';

  @override
  String get bugReportDraw => 'Dibujar';

  @override
  String get settingsReportBug => 'Informar de un error';

  @override
  String get settingsShakeToReport => 'Agitar para informar';

  @override
  String get settingsShakeToReportDetail =>
      'Agita el teléfono para informar de un problema';

  @override
  String get notificationsTitle => 'Notificaciones';

  @override
  String get notificationsEmpty =>
      'Aún no hay nada.\nSeguidores, valoraciones y guardados aparecerán aquí.';

  @override
  String notificationsCountLabel(int count) {
    return 'Recientes · $count';
  }

  @override
  String get notificationSomeone => 'Alguien';

  @override
  String get notificationGeneric => 'Tienes una notificación nueva.';

  @override
  String get notificationTapForDetails => 'Toca para ver los detalles y apelar';

  @override
  String notificationFollowRequest(String name) {
    return '$name quiere seguirte';
  }

  @override
  String notificationNewFollower(String name) {
    return '$name empezó a seguirte';
  }

  @override
  String notificationFollowAccepted(String name) {
    return '$name aceptó tu solicitud de seguimiento';
  }

  @override
  String notificationRated(String name) {
    return '$name valoró uno de tus itinerarios';
  }

  @override
  String notificationSaved(String name) {
    return '$name guardó uno de tus itinerarios';
  }

  @override
  String notificationEditorAdded(String name, String title) {
    return '$name te añadió como editor de «$title»';
  }

  @override
  String notificationEditorAddedUntitled(String name) {
    return '$name te añadió como editor de un itinerario';
  }

  @override
  String get notificationEditorAddedDetail =>
      'Ahora puedes editar sus paradas, su descripción y sus notas';

  @override
  String notificationViewerAdded(String name, String title) {
    return '$name compartió «$title» contigo';
  }

  @override
  String notificationViewerAddedUntitled(String name) {
    return '$name compartió un itinerario contigo';
  }

  @override
  String get notificationViewerAddedDetail =>
      'Ahora puedes abrir este itinerario';

  @override
  String notificationHidden(String title) {
    return '«$title» se ocultó';
  }

  @override
  String get notificationHiddenUntitled => 'Uno de tus itinerarios se ocultó';

  @override
  String notificationRemoved(String title) {
    return '«$title» se eliminó';
  }

  @override
  String get notificationRemovedUntitled => 'Uno de tus itinerarios se eliminó';

  @override
  String get notificationSettingsOptionalLabel => 'Opcionales';

  @override
  String get notificationSettingsRatings => 'Valoraciones';

  @override
  String get notificationSettingsRatingsDetail =>
      'Cuando alguien valora tu itinerario';

  @override
  String get notificationSettingsSaves => 'Guardados';

  @override
  String get notificationSettingsSavesDetail =>
      'Cuando alguien guarda tu itinerario';

  @override
  String get notificationSettingsFollowAccepted => 'Solicitud aceptada';

  @override
  String get notificationSettingsFollowAcceptedDetail =>
      'Cuando alguien acepta tu solicitud de seguimiento';

  @override
  String get notificationSettingsAlwaysOnNote =>
      'Las solicitudes de seguimiento y los avisos de moderación siempre están activados. Una solicitud que nunca ves no se puede responder, y necesitas saber cuándo se oculta tu contenido para poder apelar a tiempo.';

  @override
  String settingsNotificationsOnCount(int count) {
    return '$count de 3 activadas';
  }

  @override
  String get notificationWarned => 'Has recibido una advertencia de moderación';

  @override
  String get notificationWarnedDetail => 'Toca para ver por qué y apelar';

  @override
  String get helpCenterFaqLabel => 'Preguntas frecuentes';

  @override
  String get helpCenterGetHelpLabel => 'Obtener ayuda';

  @override
  String get helpCenterLegalLabel => 'Legal';

  @override
  String get helpCenterContactSupport => 'Contactar con soporte';

  @override
  String get helpCenterContactSupportSubtitle =>
      'Escríbenos sobre cualquier otra cosa';

  @override
  String get helpCenterGeneralEnquiries => 'Consultas generales';

  @override
  String get helpCenterGeneralEnquiriesSubtitle =>
      'Prensa, colaboraciones y temas comerciales';

  @override
  String get helpCenterFullSite => 'Centro de ayuda completo';

  @override
  String get helpCenterFullSiteSubtitle =>
      'Más guías y respuestas en ntripi.app';

  @override
  String get helpCenterAccountStatusSubtitle =>
      'Ver decisiones de moderación y apelar';

  @override
  String get faqItineraryQ => '¿Qué es un itinerario?';

  @override
  String get faqItineraryA =>
      'Un itinerario es un viaje que construyes parada a parada — sitios para comer, dormir, ver o simplemente pasar, en el orden en que los visitarás. Puedes guardarlo solo para ti, compartirlo con tus seguidores o publicarlo para todo el mundo.';

  @override
  String get faqTracksQ => '¿Qué son las paradas paralelas?';

  @override
  String get faqTracksA =>
      'Algunas partes de un viaje tienen más de una buena respuesta. Las paradas paralelas se colocan una junto a otra en el mismo punto del recorrido — dos maneras de pasar la misma tarde. Añade una cuando quieras ofrecer una elección en lugar de una ruta fija.';

  @override
  String get faqVisibilityQ => '¿Quién puede ver mi itinerario?';

  @override
  String get faqVisibilityA =>
      'Lo decides tú, itinerario a itinerario. Solo yo lo mantiene privado y es la opción por defecto. Seguidores lo muestra a quienes te siguen. Restringido lo muestra solo a las personas que elijas. Público lo pone en descubrimiento para todo el mundo.';

  @override
  String get faqRatingsQ => '¿Cómo funcionan las valoraciones?';

  @override
  String get faqRatingsA =>
      'Solo es obligatoria una puntuación general del 1 al 5. También puedes valorar la seguridad, la experiencia, la accesibilidad, si es apto para familias y cuánta gente había. Esas medias solo aparecen cuando al menos tres personas han valorado el itinerario, para que una sola opinión nunca parezca un veredicto.';

  @override
  String get faqSaveQ => '¿Para qué sirve guardar?';

  @override
  String get faqSaveA =>
      'Guardar conserva el itinerario de otra persona en tu pestaña Guardados para que puedas encontrarlo de nuevo. A su autor se le avisa de que lo has guardado, pero nadie más ve tu lista.';

  @override
  String get faqPrivateAccountQ => '¿Qué es una cuenta privada?';

  @override
  String get faqPrivateAccountA =>
      'Con una cuenta privada, la gente tiene que pedirlo antes de poder seguirte, y tú aceptas o rechazas cada solicitud. Una vez aceptadas, pueden ver los itinerarios que compartes con tus seguidores.';

  @override
  String get faqBlockReportQ => '¿Cómo bloqueo o denuncio a alguien?';

  @override
  String get faqBlockReportA =>
      'Abre su perfil y usa el menú de la esquina superior. Bloquear os oculta mutuamente en ambas direcciones y puedes deshacerlo cuando quieras desde Ajustes. Denunciar envía el contenido a nuestro equipo de moderación y nunca le dice a la otra persona quién la denunció.';

  @override
  String get faqStaleEditQ =>
      '¿Por qué me dijo que el itinerario había cambiado?';

  @override
  String get faqStaleEditA =>
      'Alguien con acceso — o tú mismo, desde otro dispositivo — modificó el itinerario mientras tu editor estaba abierto. Recarga para traer su versión y vuelve a hacer tu cambio. Esto es lo que evita que dos ediciones se sobrescriban en silencio.';

  @override
  String get reportBugShakeHeadline => 'Agita tu teléfono';

  @override
  String get reportBugShakeBody =>
      'No informes de un problema desde aquí. Vuelve a donde ocurrió y agita tu teléfono — capturaremos esa pantalla para que puedas rodear exactamente lo que falló.';

  @override
  String get reportBugStepsLabel => 'Cómo funciona';

  @override
  String get reportBugShakeStep1 =>
      'Vuelve a la pantalla donde ocurrió el problema';

  @override
  String get reportBugShakeStep2 => 'Agita tu teléfono';

  @override
  String get reportBugShakeStep3 => 'Rodea el problema y cuéntanos qué pasó';

  @override
  String get reportBugGestureOff =>
      'Agitar para informar está desactivado. Actívalo para usar el gesto.';

  @override
  String get reportBugWebBody =>
      'Agitar no está disponible en el navegador. Usa el botón de abajo para enviarnos un informe sobre esta página.';

  @override
  String get aboutTagline => 'Itinerarios de viaje, compartidos.';

  @override
  String get aboutBody =>
      'Ntripi es donde quienes viajan construyen sus rutas parada a parada y comparten lo que de verdad funcionó. Cada itinerario es tuyo hasta que decidas lo contrario — mantenlo privado, compártelo con quien elijas o publícalo para que cualquiera pueda seguirlo.';

  @override
  String get aboutVersion => 'Versión';

  @override
  String get aboutWebsite => 'Sitio web';

  @override
  String get aboutLicenses => 'Licencias de código abierto';

  @override
  String aboutCopyright(int year) {
    return '© $year Ntripi';
  }

  @override
  String get notificationDelete => 'Eliminar notificación';

  @override
  String get notificationDeleted => 'Notificación eliminada';

  @override
  String get notificationsClearAll => 'Borrar todo';

  @override
  String get notificationsClearAllTitle => '¿Borrar todas las notificaciones?';

  @override
  String get notificationsClearAllMessage =>
      'Se eliminarán todas las notificaciones de tu lista. Los avisos de moderación permanecen en tu página Estado de la cuenta.';

  @override
  String get apiErrorItineraryLocked =>
      'Otra persona está editando este itinerario ahora mismo.';

  @override
  String get apiErrorEditLockRequired =>
      'Empieza a editar antes de guardar los cambios.';

  @override
  String get apiErrorEditLockLost =>
      'Alguien tomó el control de tu sesión de edición. Tus cambios no se guardaron.';

  @override
  String get apiErrorEditorCannotView =>
      'Esta persona no puede ver este itinerario, así que no puede editarlo.';

  @override
  String get apiErrorEditorExists =>
      'Esta persona ya puede editar este itinerario.';

  @override
  String get apiErrorEditorNotFound =>
      'Esta persona no es editor de este itinerario.';

  @override
  String get apiErrorEditorIsOwner =>
      'Ya tienes todos los permisos de edición.';

  @override
  String get editorsTitle => 'Quién puede editar';

  @override
  String get editorsSubtitle =>
      'Los editores pueden cambiar la descripción, las paradas y las notas. Solo tú puedes eliminar el viaje, cambiar quién puede verlo o gestionar esta lista.';

  @override
  String get editorsEmpty => 'Nadie más puede editar este viaje todavía.';

  @override
  String get editorsAdd => 'Añadir un editor';

  @override
  String get editorsSearchHint => 'Buscar por nombre de usuario';

  @override
  String get editorsRemoveTitle => '¿Quitar editor?';

  @override
  String editorsRemoveMessage(Object name) {
    return '$name ya no podrá cambiar este viaje. Lo que ya haya añadido se queda.';
  }

  @override
  String editorsRemoved(Object name) {
    return '$name ya no puede editar';
  }

  @override
  String get editorsGrantViewTitle => '¿Darle acceso también?';

  @override
  String editorsGrantViewMessage(Object name) {
    return '$name todavía no puede ver este viaje. Añádela a las personas que pueden verlo para que pueda editarlo.';
  }

  @override
  String get editorsGrantViewConfirm => 'Añadir y dar acceso';

  @override
  String editorsChangeVisibilityMessage(Object name) {
    return '$name no puede ver este viaje. Cambia primero quién puede verlo y luego añádela como editor.';
  }

  @override
  String get editorsOpenVisibility => 'Cambiar visibilidad';

  @override
  String get editorsLeaveRowTitle => 'Eres editor de este itinerario';

  @override
  String get editorsLeaveRowLabel => 'QUITARME COMO EDITOR';

  @override
  String get editorsLeaveTitle => '¿Quitarme como editor?';

  @override
  String get editorsLeaveMessage =>
      'Ya no podrás modificar este itinerario. Lo que hayas añadido se queda, y podrás seguir viéndolo. Solo el propietario puede volver a hacerte editor.';

  @override
  String get editorsLeaveConfirm => 'Quitarme';

  @override
  String get editorsLeft => 'Ya no eres editor de este itinerario';

  @override
  String editLockSomeoneEditing(Object name) {
    return '$name está editando';
  }

  @override
  String editLockSomeoneEditingIdle(Object name) {
    return '$name está editando · ausente';
  }

  @override
  String editLockAvailableIn(Object time) {
    return 'Podrás tomar el control en $time';
  }

  @override
  String get editLockAvailableNow => 'Ya puedes tomar el control';

  @override
  String get editLockTakeOver => 'Tomar el control';

  @override
  String get editLockYouElsewhere => 'Estás editando esto en otro dispositivo';

  @override
  String get editLockMoveHere => 'Seguir aquí';

  @override
  String get editLockMoveHereMessage =>
      'Tu otro dispositivo no podrá guardar. Lo que no se haya guardado allí se queda en ese dispositivo.';

  @override
  String get editLockLostTitle =>
      'Alguien tomó el control de tu sesión de edición';

  @override
  String editLockLostMessage(Object name) {
    return '$name está editando ahora, así que este cambio no se guardó. Tu texto sigue aquí: copia lo que necesites o intenta recuperar la sesión.';
  }

  @override
  String get editLockLostMessageUnknown =>
      'Otra persona está editando ahora, así que este cambio no se guardó. Tu texto sigue aquí: copia lo que necesites o intenta recuperar la sesión.';

  @override
  String get editLockReclaim => 'Intentar recuperarla';

  @override
  String get editModeLeaveAfterSave =>
      'Guardando tus cambios… Saldrás del modo de edición en cuanto se guarden.';

  @override
  String get editModeStayedAfterFailedSave =>
      'Tu cambio no se guardó, así que sigues en modo de edición.';

  @override
  String get editLockReclaimed => 'Vuelves a estar editando';

  @override
  String get editLockCopyText => 'Copiar mi texto';

  @override
  String get editLockCopied => 'Copiado';

  @override
  String get editLockOwnerCanReclaim =>
      'Este viaje es tuyo: puedes tomar el control en cualquier momento.';

  @override
  String get translationSeeTranslation => 'Ver traducción';

  @override
  String get translationSeeOriginal => 'Ver original';

  @override
  String get translationAutoTranslated => 'Traducido automáticamente';

  @override
  String get translationTranslating => 'Traduciendo…';

  @override
  String get translationUnavailable =>
      'La traducción no está disponible en este momento.';

  @override
  String get translationRateLimited =>
      'Has alcanzado el límite de traducciones. Inténtalo de nuevo más tarde.';

  @override
  String get translationFailed =>
      'No se pudo traducir. Comprueba tu conexión e inténtalo de nuevo.';

  @override
  String get translationTranslatedMarker => 'Título traducido';

  @override
  String get apiErrorTranslationLanguageUnsupported =>
      'La traducción a este idioma no está disponible.';

  @override
  String textRuleNoLinks(String match) {
    return 'Aquí no se pueden añadir enlaces: quita «$match».';
  }

  @override
  String get apiErrorTextContainsLink => 'Aquí no se pueden añadir enlaces.';

  @override
  String get useAsMapLink => 'Usar como enlace de Google Maps de la parada';

  @override
  String usernameLooksLikeLink(String match) {
    return 'Un nombre de usuario no puede parecer una dirección web («$match»).';
  }

  @override
  String textRuleTooLong(int limit) {
    String _temp0 = intl.Intl.pluralLogic(
      limit,
      locale: localeName,
      other: 'Demasiado largo: $limit caracteres como máximo.',
      one: 'Demasiado largo: $limit carácter como máximo.',
    );
    return '$_temp0';
  }

  @override
  String get errorInvalidInput =>
      'Algo de lo que has introducido no se puede guardar así. Revísalo e inténtalo de nuevo.';

  @override
  String get formLabelRecommendedTime => 'TIEMPO RECOMENDADO DE ESTANCIA';

  @override
  String get recommendedTimeHelp =>
      'Opcional. El tiempo mínimo que pide este viaje: lo que le dirías a un amigo que reserve. Donde se muestra la duración del viaje, sustituye al total calculado a partir de las paradas, seguido de un +. Vuelve a poner la rueda a cero para quitarlo.';

  @override
  String get addRecommendedTime => 'Añadir el tiempo recomendado de estancia';

  @override
  String tripLengthAtLeastShort(String duration) {
    return '$duration+';
  }

  @override
  String recommendedTimeAtLeast(String duration) {
    return 'Al menos $duration';
  }

  @override
  String durationDaysLong(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count días',
      one: '$count día',
    );
    return '$_temp0';
  }

  @override
  String durationHoursLong(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count horas',
      one: '$count hora',
    );
    return '$_temp0';
  }

  @override
  String durationMinutesLong(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutos',
      one: '$count minuto',
    );
    return '$_temp0';
  }

  @override
  String get durationLongSeparator => ', ';

  @override
  String get changeEmailTitle => 'Dirección de correo';

  @override
  String changeEmailRowPending(String email) {
    return 'Cambiando a $email';
  }

  @override
  String get changeEmailCurrentLabel => 'Dirección actual';

  @override
  String get changeEmailIntro =>
      'Enviaremos un enlace a tu nueva dirección y otro a la actual. Tu dirección cambia cuando abras los dos, antes de 24 horas. Entonces se cierra la sesión en todos los dispositivos y vuelves a iniciarla con la nueva dirección.';

  @override
  String get changeEmailGoogleEndsWithPassword =>
      'Tu inicio de sesión con Google está ligado a tu dirección actual y termina con el cambio. Después, inicia sesión con tu contraseña, o con Google si la nueva dirección es una cuenta de Google.';

  @override
  String get changeEmailGoogleEndsNoPassword =>
      'Tu inicio de sesión con Google está ligado a tu dirección actual y termina con el cambio. Después, inicia sesión con Google si la nueva dirección es una cuenta de Google; si no lo es, elige una contraseña con «¿Olvidaste tu contraseña?» en la pantalla de inicio de sesión.';

  @override
  String get dobCorrectionTitle => 'Fecha de nacimiento';

  @override
  String dobCorrectionRowPending(String date) {
    return 'Corrección solicitada: $date';
  }

  @override
  String get dobCorrectionCurrentLabel => 'En tu cuenta';

  @override
  String get dobSourceSelf => 'La introdujiste tú';

  @override
  String get dobSourceGoogle => 'De tu cuenta de Google';

  @override
  String get dobSourceCorrected => 'Corregida por un moderador';

  @override
  String get dobCorrectionIntro =>
      'Si esta fecha es incorrecta, pide una corrección. Una persona revisa cada solicitud y nunca pedimos pruebas de edad. Si la corrección no se puede confirmar, tu cuenta conserva esta fecha.';

  @override
  String get dobCorrectionNewLabel => 'Fecha correcta';

  @override
  String get dobCorrectionSubmit => 'Pedir la corrección';

  @override
  String dobCorrectionUnderageTitle(int age) {
    return '¿Menos de $age años?';
  }

  @override
  String dobCorrectionUnderageBody(int age, int days) {
    return 'Con esta fecha tienes menos de $age años, la edad mínima en Ntripi. Si la envías, un moderador suspenderá tu cuenta, que se eliminará con su contenido $days días después salvo que apeles.';
  }

  @override
  String get dobCorrectionUnderageSend => 'Enviar de todos modos';

  @override
  String get dobCorrectionPendingTitle => 'Corrección solicitada';

  @override
  String dobCorrectionPendingBody(String date) {
    return 'Un moderador revisará la fecha que pediste: $date. Te enviaremos la decisión por correo.';
  }

  @override
  String dobCorrectionPendingUnderage(int age) {
    return 'Confirmaste que con esta fecha tienes menos de $age años: un moderador suspenderá tu cuenta.';
  }

  @override
  String get dobCorrectionWithdraw => 'Retirar la solicitud';

  @override
  String dobCorrectionWithdrawConfirm(String date) {
    return '¿Retirar tu solicitud de cambiar tu fecha de nacimiento a $date?';
  }

  @override
  String get dobCorrectionKeep => 'Mantenerla';

  @override
  String get dobCorrectionWithdrawn => 'Solicitud retirada';

  @override
  String dobCorrectionLastApproved(String date) {
    return 'Tu última corrección se aprobó el $date.';
  }

  @override
  String dobCorrectionLastDeclined(String date) {
    return 'Tu última solicitud se rechazó el $date, así que tu cuenta conservó su fecha.';
  }

  @override
  String get apiErrorDobNotDeclared =>
      'Esta cuenta aún no tiene una fecha de nacimiento que corregir.';

  @override
  String get apiErrorDobSameAsCurrent =>
      'Esta ya es la fecha de nacimiento de tu cuenta.';

  @override
  String get apiErrorUnderageConfirmationRequired =>
      'Esta fecha está por debajo de la edad mínima: primero confirma el aviso.';

  @override
  String get apiErrorDobCorrectionLimited =>
      'Puedes pedir una corrección de la fecha de nacimiento dos veces al día. Vuelve a intentarlo mañana.';

  @override
  String get changeEmailNewLabel => 'Nueva dirección de correo';

  @override
  String get changeEmailLostOld => 'Ya no puedo abrir mi dirección actual';

  @override
  String get changeEmailLostOldHelp =>
      'Entonces el cambio se hará después de 7 días. Avisamos a tu dirección actual y, hasta entonces, el cambio se puede cancelar desde allí o desde aquí.';

  @override
  String get changeEmailPasswordLabel => 'Tu contraseña';

  @override
  String get changeEmailSubmit => 'Enviar los enlaces';

  @override
  String get changeEmailGoogleExplain =>
      'Inicias sesión con Google, así que confirma con Google que eres tú.';

  @override
  String get changeEmailGoogleButton => 'Confirmar con Google y enviar';

  @override
  String get changeEmailGoogleAlternative =>
      'O confirma con Google en lugar de tu contraseña.';

  @override
  String get changeEmailPendingBothTitle => 'Esperando a las dos direcciones';

  @override
  String changeEmailPendingBothBody(String email) {
    return 'Abre el enlace que enviamos a $email y el que enviamos a tu dirección actual. Los dos enlaces funcionan durante 24 horas.';
  }

  @override
  String get changeEmailOldApproved => 'Aprobado desde tu dirección actual';

  @override
  String get changeEmailOldWaiting =>
      'Aún sin aprobar desde tu dirección actual';

  @override
  String get changeEmailNewConfirmed => 'Confirmado desde la nueva dirección';

  @override
  String get changeEmailNewWaiting =>
      'Aún sin confirmar desde la nueva dirección';

  @override
  String changeEmailPendingWaitTitle(String date) {
    return 'Tu dirección cambia el $date';
  }

  @override
  String changeEmailPendingWaitBody(String email) {
    return 'Hemos avisado a tu dirección actual. Salvo que se cancele, ese día enviaremos un enlace a $email; ábrelo para terminar.';
  }

  @override
  String get changeEmailPendingLinkSentTitle => 'Un último paso';

  @override
  String changeEmailPendingLinkSentBody(String email) {
    return 'Hemos enviado un enlace a $email. Ábrelo antes de 24 horas para terminar el cambio.';
  }

  @override
  String get changeEmailCancel => 'Cancelar este cambio';

  @override
  String changeEmailCancelConfirm(String email) {
    return '¿Cancelar el cambio a $email? Puedes volver a pedirlo, dos veces al día como máximo.';
  }

  @override
  String get changeEmailKeep => 'Mantener el cambio';

  @override
  String get changeEmailCancelled => 'Se ha cancelado el cambio.';

  @override
  String get changeEmailUnavailable =>
      'No se puede usar esta dirección de correo.';

  @override
  String get apiErrorEmailSameAsCurrent => 'Este ya es tu correo.';

  @override
  String get apiErrorEmailChangeLimited =>
      'Puedes pedir un cambio de correo dos veces al día y cambiarlo una vez al día. Vuelve a intentarlo mañana.';

  @override
  String googleSignInUnavailableChangeEmailInBrowser(String address) {
    return 'El inicio de sesión con Google no está disponible en este dispositivo. Aun así puedes cambiar tu correo en la aplicación web, en $address.';
  }
}
