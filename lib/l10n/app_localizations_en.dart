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

  @override
  String get friendsEmptyTitle => 'Find your people';

  @override
  String get friendsEmptyBody =>
      'Add friends and family to see each other on the map and know when someone’s on the way.';

  @override
  String get friendsPointChooseTitle => 'You choose who and how long';

  @override
  String get friendsPointChooseBody =>
      'Share for 15 minutes, until tonight, or not at all.';

  @override
  String get friendsPointEtaTitle => 'See ETAs, not just dots';

  @override
  String get friendsPointEtaBody =>
      'Know how far away someone is and when they’ll arrive.';

  @override
  String get friendsPointStopTitle => 'Stop any time';

  @override
  String get friendsPointStopBody => 'One tap ends sharing for everyone.';

  @override
  String get addFriends => 'Add friends';

  @override
  String get inviteWithLink => 'Invite with a link';

  @override
  String get friendsSignInTitle => 'Sign in to add friends';

  @override
  String get addFriend => 'Add friend';

  @override
  String get requestsSection => 'Requests';

  @override
  String get sentSection => 'Sent';

  @override
  String friendsSection(int count) {
    return 'Friends · $count';
  }

  @override
  String get accept => 'Accept';

  @override
  String get decline => 'Decline';

  @override
  String acceptFrom(String name) {
    return 'Accept $name';
  }

  @override
  String declineFrom(String name) {
    return 'Decline $name';
  }

  @override
  String get cancelRequest => 'Cancel';

  @override
  String cancelRequestTo(String name) {
    return 'Cancel request to $name';
  }

  @override
  String get findByUsername => '@username';

  @override
  String get findByUsernameLabel => 'Find by username';

  @override
  String get noUserFound => 'No one with that username';

  @override
  String get yourCtrlGoId => 'Your ctrlGo ID';

  @override
  String get letFriendScan => 'Let a friend scan your code';

  @override
  String get showMyCode => 'Show my code';

  @override
  String get scanCode => 'Scan code';

  @override
  String get inviteLink => 'Invite link';

  @override
  String inviteMessage(String link) {
    return 'Add me on ctrlGo: $link';
  }

  @override
  String get addFriendHelp =>
      'Friends only see your location when you choose to share it. Adding someone shares nothing by itself.';

  @override
  String get add => 'Add';

  @override
  String get requested => 'Requested';

  @override
  String get alreadyFriends => 'Friends';

  @override
  String get you => 'You';

  @override
  String get scanTitle => 'Scan a ctrlGo code';

  @override
  String get scanHint => 'Point at a friend’s code';

  @override
  String get notACtrlGoCode => 'That’s not a ctrlGo code';

  @override
  String friendsSince(String username, DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMM(localeName);
    final String dateString = dateDateFormat.format(date);

    return '@$username · friends since $dateString';
  }

  @override
  String get removeFriend => 'Remove friend';

  @override
  String blockName(String name) {
    return 'Block $name';
  }

  @override
  String removeTitle(String name) {
    return 'Remove $name?';
  }

  @override
  String get removeBody =>
      'You’ll stop seeing each other’s location and leave any shared groups. You can add each other again later.';

  @override
  String get remove => 'Remove';

  @override
  String blockTitle(String name) {
    return 'Block $name?';
  }

  @override
  String get blockBody =>
      'They won’t be able to find you, see your location or invite you to groups. We won’t tell them.';

  @override
  String get block => 'Block';

  @override
  String friendOptions(String name) {
    return '$name, friend settings';
  }

  @override
  String get somethingWentWrong => 'Something went wrong. Try again.';

  @override
  String get shareMyLocationTitle => 'Share my location';

  @override
  String get close => 'Close';

  @override
  String get forHowLong => 'For how long';

  @override
  String get duration15 => '15 min';

  @override
  String get duration1h => '1 hour';

  @override
  String get durationToday => 'Today';

  @override
  String get durationAlways => 'Always';

  @override
  String untilTime(String time) {
    return 'til $time';
  }

  @override
  String get for24Hours => '24 h, renewable';

  @override
  String get whatTheySee => 'What they see';

  @override
  String get liveLocation => 'Live location';

  @override
  String get etaOnly => 'ETA only';

  @override
  String get shareWith => 'With';

  @override
  String selectedCount(int count) {
    return '$count selected';
  }

  @override
  String shareStopsAt(String time) {
    return 'Sharing stops by itself at $time. You can stop it any time from Friends.';
  }

  @override
  String get shareAlwaysNote =>
      'Sharing stops after 24 hours unless you keep it going. You can stop it any time from Friends.';

  @override
  String get pickSomeone => 'Pick at least one person';

  @override
  String shareWithCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Share with $count people',
      one: 'Share with 1 person',
    );
    return '$_temp0';
  }

  @override
  String get youreSharing => 'You’re sharing your location';

  @override
  String sharingVisibleUntil(String what, String who, String time) {
    return '$what is visible to $who until $time.';
  }

  @override
  String get yourEta => 'Your ETA';

  @override
  String andJoin(String first, String last) {
    return '$first and $last';
  }

  @override
  String get keepSharing => 'Keep sharing 24 more hours';

  @override
  String get stopSharingNow => 'Stop sharing now';

  @override
  String get noFriendsToShare =>
      'Add a friend first, then you can share with them.';

  @override
  String friendSelected(String name) {
    return '$name, selected';
  }

  @override
  String get sharingNotificationTitle => 'Sharing your location';

  @override
  String get sharingNotificationText =>
      'ctrlGo is sharing your location until you stop. Open to stop.';

  @override
  String sharingWithYouSection(int count) {
    return 'Sharing with you · $count';
  }

  @override
  String get notSharingSection => 'Not sharing';

  @override
  String get updatedNow => 'Updated now';

  @override
  String updatedAgo(String age) {
    return 'Updated $age ago';
  }

  @override
  String get sharingEtaOnly => 'Sharing ETA only';

  @override
  String get waitingForLocation => 'Waiting for location';

  @override
  String friendLiveLabel(String name, String status) {
    return '$name, sharing live, $status';
  }

  @override
  String friendStaleLabel(String name, String status) {
    return '$name, last seen, $status';
  }

  @override
  String get friendsOnMap => 'Friends on the map';

  @override
  String friendsSharingLive(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count friends sharing live',
      one: '1 friend sharing live',
      zero: 'Nobody is sharing live',
    );
    return '$_temp0';
  }

  @override
  String get backToFriends => 'Back to friends';

  @override
  String get showEveryone => 'Show everyone';

  @override
  String get fromYou => 'from you';

  @override
  String movingAt(int speed) {
    return 'Moving · $speed km/h';
  }

  @override
  String get still => 'Still';

  @override
  String driveTime(String time) {
    return '$time drive';
  }

  @override
  String batteryPercent(int percent) {
    return '$percent%';
  }

  @override
  String batteryLabel(int percent) {
    return 'Battery $percent%';
  }

  @override
  String get directions => 'Directions';

  @override
  String get notifyMe => 'Notify me';

  @override
  String get notifying => 'Notifying';

  @override
  String youreSharingLeft(String time) {
    return 'You’re sharing · $time left';
  }

  @override
  String get manage => 'Manage';

  @override
  String friendPinLabel(String name, String status) {
    return '$name, $status';
  }

  @override
  String get nobodySharingLive =>
      'When friends share their live location with you, they’ll show here.';

  @override
  String get mapNeedsKey =>
      'The map needs a Google Maps key. Add one to env.json and run with --dart-define-from-file=env.json (README › Setup).';

  @override
  String sharingLiveWith(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Sharing live with $count',
      one: 'Sharing live with 1',
    );
    return '$_temp0';
  }

  @override
  String sharingEtaWith(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Sharing your ETA with $count',
      one: 'Sharing your ETA with 1',
    );
    return '$_temp0';
  }

  @override
  String namesUntil(String names, String time) {
    return '$names · until $time';
  }

  @override
  String get stop => 'Stop';

  @override
  String get stopSharing => 'Stop sharing';

  @override
  String get notSharingTitle => 'Not sharing your location';

  @override
  String get notSharingBody => 'Only you can see where you are';

  @override
  String get share => 'Share';

  @override
  String get sharingStopped => 'Location sharing stopped';

  @override
  String get sharingLiveShort => 'Sharing live';

  @override
  String get sharingEtaShort => 'Sharing ETA';

  @override
  String get privacyTitle => 'Privacy & location';

  @override
  String get privacyRowBody => 'Who sees you, permission, history';

  @override
  String endsAt(String time) {
    return 'Ends automatically at $time';
  }

  @override
  String get stopAll => 'Stop all';

  @override
  String get stopAllLabel => 'Stop sharing with everyone';

  @override
  String get noOneCanSeeYou => 'No one can see you';

  @override
  String get noOneCanSeeYouBody => 'Only you can see where you are';

  @override
  String get whoCanSee => 'Who can see your location';

  @override
  String liveUntil(String time) {
    return 'Live · until $time';
  }

  @override
  String etaUntil(String time) {
    return 'ETA · until $time';
  }

  @override
  String get notSharingShort => 'Not sharing';

  @override
  String shareWithName(String name) {
    return 'Share with $name';
  }

  @override
  String get locationPermission => 'Location permission';

  @override
  String get permissionAlways => 'Always';

  @override
  String get permissionAlwaysBody =>
      'Friends see you even when the app is closed';

  @override
  String get permissionWhileUsing => 'While using the app';

  @override
  String get permissionWhileUsingBody => 'Recommended';

  @override
  String get permissionNever => 'Never';

  @override
  String get permissionNeverBody => 'Maps and sharing won’t work';

  @override
  String get permissionAlwaysNote =>
      'Friends see your live location in the background. Uses a little more battery.';

  @override
  String get permissionWhileUsingNote =>
      'When ctrlGo is closed, friends see where you last were and when. Choose Always to keep sharing live.';

  @override
  String get permissionNeverNote =>
      'ctrlGo can’t show where you are or share your location. You can still search and browse the map.';

  @override
  String get permissionChangeInSettings => 'Change this in Settings';

  @override
  String get dataSection => 'Data';

  @override
  String get preciseLocation => 'Precise location';

  @override
  String get preciseLocationBody => 'Needed for turn-by-turn directions';

  @override
  String get locationHistory => 'Location history';

  @override
  String get locationHistoryBody => 'Off · nothing is stored';

  @override
  String get deleteRecents => 'Delete recent searches';

  @override
  String get deleteRecentsTitle => 'Delete recent searches?';

  @override
  String get deleteRecentsBody =>
      'Your search history on this phone will be cleared. Saved places stay.';

  @override
  String get delete => 'Delete';

  @override
  String get recentsDeleted => 'Recent searches deleted';

  @override
  String get shareMyEtaTitle => 'Share my ETA';

  @override
  String get untilYouArrive => 'Until you arrive';

  @override
  String untilYouArriveAt(String place) {
    return 'Stops by itself when you arrive at $place.';
  }

  @override
  String sharingVisibleUntilArrive(String what, String who) {
    return '$what is visible to $who until you arrive.';
  }

  @override
  String etaToPlace(String place, String time) {
    return 'ETA $place $time';
  }

  @override
  String etaSharingEnded(String who) {
    return 'ETA sharing with $who ended when you arrived. Your live location is no longer shared.';
  }

  @override
  String get modeMotorcycle => 'Motorcycle';

  @override
  String get routeOptions => 'Route options';

  @override
  String get vehicle => 'Vehicle';

  @override
  String get avoid => 'Avoid';

  @override
  String get avoidTolls => 'Tolls';

  @override
  String get avoidTollsBody =>
      'Best effort: Google can’t always avoid tolls in Malaysia';

  @override
  String get avoidHighways => 'Highways';

  @override
  String get avoidHighwaysBody => 'Uses city roads; usually slower';

  @override
  String get avoidFerries => 'Ferries';

  @override
  String get avoidFerriesBody => 'Rare in the Klang Valley';

  @override
  String avoidLabel(String what) {
    return 'Avoid $what';
  }

  @override
  String get motorcycleNote =>
      'Motorcycle routes come from Google’s two-wheeler routing, which keeps bikes off roads closed to them.';

  @override
  String get tollsOnTrip => 'Tolls on this trip';

  @override
  String get routeHasTolls => 'This route uses a toll road';

  @override
  String get routeNoTolls => 'Google shows no toll roads on this route';

  @override
  String get tollsUnknown => 'Pick a driving route to see its tolls';

  @override
  String get tollNote =>
      'Google doesn’t give toll prices in Malaysia, so ctrlGo shows whether a route has tolls, not how much. Tap Done to recalculate routes.';

  @override
  String get tollsTag => 'Tolls';
}
