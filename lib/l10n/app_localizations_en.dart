// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get tabExplore => 'Explore';

  @override
  String get tabFriends => 'Friends';

  @override
  String get tabSaved => 'Saved';

  @override
  String get tabProfile => 'Profile';

  @override
  String get mainNavigation => 'Main';

  @override
  String get getDirections => 'Get directions';

  @override
  String get shareMyLocation => 'Share my location';

  @override
  String get addSavedPlace => 'Add a saved place';

  @override
  String get locationAskTitle => 'See where you are';

  @override
  String get locationAskBody =>
      'ctrlGo uses your location to show where you are and give turn-by-turn directions. It is only shared with friends when you choose.';

  @override
  String get locationAskContinue => 'Continue';

  @override
  String get locationOffTitle => 'Location is turned off';

  @override
  String get locationOffBody =>
      'ctrlGo needs your location to show where you are and give turn-by-turn directions. It is only shared with friends when you choose.';

  @override
  String get locationSettingsPathAndroid =>
      'Settings › Apps › ctrlGo › Permissions › Location › ';

  @override
  String get locationSettingsValueAndroid => 'Allow only while using the app';

  @override
  String get locationSettingsPathIos => 'Settings › ctrlGo › Location › ';

  @override
  String get locationSettingsValueIos => 'While Using the App';

  @override
  String get openSettings => 'Open Settings';

  @override
  String get searchWithoutLocation => 'Search without location';

  @override
  String get whereTo => 'Where to?';

  @override
  String get voiceSearch => 'Voice search';

  @override
  String get chipHome => 'Home';

  @override
  String get chipWork => 'Work';

  @override
  String get mapLayers => 'Show traffic';

  @override
  String get recentre => 'Centre on your location';

  @override
  String get yourLocation => 'Your location';

  @override
  String get cancel => 'Cancel';

  @override
  String get searchHint => 'Search places, addresses';

  @override
  String get clearSearch => 'Clear search';

  @override
  String get suggestions => 'Suggestions';

  @override
  String get loadingSuggestions => 'Loading suggestions';

  @override
  String get noPlacesMatch => 'No places match that';

  @override
  String get suggestionsFailed =>
      'Couldn\'t load suggestions. Saved places still work.';

  @override
  String get tryAgain => 'Try again';

  @override
  String get placeTypeMall => 'Shopping mall';

  @override
  String get placeTypePark => 'Park';

  @override
  String get placeTypeStation => 'Station';

  @override
  String get placeTypeRestaurant => 'Restaurant';

  @override
  String get placeTypeCafe => 'Café';

  @override
  String get recent => 'Recent';

  @override
  String get clear => 'Clear';

  @override
  String get clearRecents => 'Clear recent searches';

  @override
  String get searchEmptyBody =>
      'Check the spelling, use fewer words, or search a nearby landmark or street.';

  @override
  String get tryLabel => 'Try';

  @override
  String get dropPin => 'Drop a pin instead';

  @override
  String get dropPinSub => 'Pick the spot on the map and save it';

  @override
  String get today => 'today';

  @override
  String get yesterday => 'yesterday';

  @override
  String get edit => 'Edit';

  @override
  String get done => 'Done';

  @override
  String get save => 'Save';

  @override
  String favouritesCount(int count) {
    return 'Favourites · $count';
  }

  @override
  String get addHome => 'Add your home';

  @override
  String get addWork => 'Add your work';

  @override
  String get noFavourites => 'Places you save show up here.';

  @override
  String removedPlace(String name) {
    return 'Removed “$name”';
  }

  @override
  String get undo => 'Undo';

  @override
  String removePlace(String name) {
    return 'Remove $name';
  }

  @override
  String placeOptions(String name) {
    return 'Edit $name';
  }

  @override
  String travelTime(String time) {
    return '$time away';
  }

  @override
  String get editPlace => 'Edit place';

  @override
  String get newPlace => 'New place';

  @override
  String get adjustPin => 'Adjust pin';

  @override
  String get nameLabel => 'Name';

  @override
  String get saveAs => 'Save as';

  @override
  String get kindHome => 'Home';

  @override
  String get kindWork => 'Work';

  @override
  String get kindFavourite => 'Favourite';

  @override
  String get kindCustom => 'Custom';

  @override
  String replacesUnique(String name) {
    return 'Replaces “$name”, which moves to your favourites.';
  }

  @override
  String get iconColour => 'Icon colour';

  @override
  String get toneOrange => 'Orange';

  @override
  String get toneYellow => 'Yellow';

  @override
  String get toneGreen => 'Green';

  @override
  String get toneBlue => 'Blue';

  @override
  String get tonePink => 'Pink';

  @override
  String get tonePurple => 'Purple';

  @override
  String get deletePlace => 'Delete place';

  @override
  String get mapPinPreview => 'Map preview of the saved spot';

  @override
  String get back => 'Back';

  @override
  String get swapEnds => 'Swap start and destination';

  @override
  String get travelMode => 'Travel mode';

  @override
  String get modeCar => 'Car';

  @override
  String get modeWalk => 'Walk';

  @override
  String get fastest => 'Fastest';

  @override
  String slowerBy(int minutes) {
    return '+$minutes min';
  }

  @override
  String get trafficClear => 'light traffic';

  @override
  String get trafficModerate => 'moderate traffic';

  @override
  String get trafficHeavy => 'heavy traffic';

  @override
  String routeLabel(int n, String time, String distance, String traffic) {
    return 'Route $n, $time, $distance, $traffic';
  }

  @override
  String viaRoad(String road) {
    return 'via $road';
  }

  @override
  String startIn(String time) {
    return 'Start · $time';
  }

  @override
  String get start => 'Start';

  @override
  String get shareEta => 'Share ETA with friends';

  @override
  String get findingRoutes => 'Finding the best routes…';

  @override
  String get findingYou => 'Finding your location…';

  @override
  String noRouteTitle(String name) {
    return 'Can’t load routes to $name';
  }

  @override
  String get noRouteBody =>
      'Check your connection and try again. Your saved places and recent searches still work offline.';

  @override
  String noRoutesFound(String name) {
    return 'No routes to $name';
  }

  @override
  String get noRoutesFoundBody =>
      'Try another way of getting there, or a nearby place.';

  @override
  String routeMap(String name) {
    return 'Map with route options to $name';
  }

  @override
  String get arrival => 'arrival';

  @override
  String get thenLabel => 'Then';

  @override
  String get endNavigation => 'End';

  @override
  String get routeOverview => 'Route overview';

  @override
  String get kmh => 'km/h';

  @override
  String speedNow(int speed) {
    return '$speed kilometres an hour';
  }

  @override
  String speedLimit(int limit) {
    return 'Speed limit $limit';
  }

  @override
  String arriveAt(String name) {
    return 'Arrive at $name';
  }

  @override
  String get maneuverStraight => 'Continue straight';

  @override
  String get maneuverLeft => 'Turn left';

  @override
  String get maneuverRight => 'Turn right';

  @override
  String get maneuverKeepLeft => 'Keep left';

  @override
  String get maneuverKeepRight => 'Keep right';

  @override
  String get maneuverUTurn => 'Make a U-turn';

  @override
  String get maneuverRoundabout => 'Take the roundabout';

  @override
  String get waitingForGps => 'Waiting for GPS…';

  @override
  String turnIn(String distance, String instruction) {
    return 'In $distance, $instruction';
  }

  @override
  String navigatingTo(String name) {
    return 'Navigating to $name';
  }

  @override
  String voiceIn(String distance, String instruction) {
    return 'In $distance, $instruction';
  }

  @override
  String voiceMetres(int metres) {
    return '$metres metres';
  }

  @override
  String voiceArrived(String name) {
    return 'You\'ve arrived at $name';
  }

  @override
  String get voiceOnMute => 'Voice guidance on, mute';

  @override
  String get voiceOffUnmute => 'Voice guidance off, turn on';

  @override
  String get slowDown => 'Slow down';

  @override
  String speedingLabel(int speed, int limit) {
    return 'Slow down: $speed kilometres an hour, limit $limit';
  }

  @override
  String get rerouting => 'Rerouting…';

  @override
  String missedTurnOnto(String road) {
    return 'You missed the turn onto $road';
  }

  @override
  String get leftRoute => 'You left the route';

  @override
  String newRoute(String change) {
    return 'New route · $change';
  }

  @override
  String minutesLonger(int minutes) {
    return '+$minutes min';
  }

  @override
  String minutesShorter(int minutes) {
    return '−$minutes min';
  }

  @override
  String get sameTime => 'same time';

  @override
  String newRouteDetail(String road, String time) {
    return 'Via $road · arrive $time';
  }

  @override
  String arriveTime(String time) {
    return 'Arrive $time';
  }

  @override
  String get ok => 'OK';

  @override
  String voiceNewRouteLonger(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes minutes',
      one: '1 minute',
    );
    return 'New route. $_temp0 longer.';
  }

  @override
  String voiceNewRouteShorter(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes minutes',
      one: '1 minute',
    );
    return 'New route. $_temp0 shorter.';
  }

  @override
  String get voiceNewRouteSame => 'New route. About the same time.';

  @override
  String get youveArrived => 'You’ve arrived';

  @override
  String get statTime => 'Time';

  @override
  String get statDistance => 'Distance';

  @override
  String get statArrived => 'Arrived';

  @override
  String get parkingNearby => 'Parking nearby';

  @override
  String parkingDetail(String name, int minutes) {
    return '$name · $minutes min walk';
  }

  @override
  String get savePlace => 'Save place';

  @override
  String get signInTitle => 'Sign in to share with friends';

  @override
  String get signInBody =>
      'An account lets friends find you, and see where you are only when you choose to share.';

  @override
  String get continueWithGoogle => 'Continue with Google';

  @override
  String get continueWithApple => 'Continue with Apple';

  @override
  String get testSignIn => 'Test sign-in (emulator)';

  @override
  String get testName => 'Test name';

  @override
  String get accountsUnavailable =>
      'Accounts aren\'t set up in this build yet. Maps, search and navigation still work.';

  @override
  String get signInFailed =>
      'Couldn\'t sign in. Check your connection and try again.';

  @override
  String get chooseUsername => 'Choose a username';

  @override
  String get usernameBody => 'Friends add you by this name.';

  @override
  String get usernameRules =>
      '3–20 characters: letters, numbers, dots and underscores';

  @override
  String get usernameTooShort => 'At least 3 characters';

  @override
  String get usernameTooLong => 'At most 20 characters';

  @override
  String get usernameBadCharacters =>
      'Only letters, numbers, dots and underscores';

  @override
  String get usernameTaken => 'That one\'s taken';

  @override
  String get usernameChecking => 'Checking…';

  @override
  String usernameAvailable(String name) {
    return '@$name is available';
  }

  @override
  String get continueLabel => 'Continue';

  @override
  String get signIn => 'Sign in';

  @override
  String get signInCardBody => 'Find friends and share your location';

  @override
  String get finishAccount => 'Choose your username';

  @override
  String get finishAccountBody => 'One step left to finish your account';

  @override
  String get signOut => 'Sign out';

  @override
  String atUsername(String name) {
    return '@$name';
  }
}
