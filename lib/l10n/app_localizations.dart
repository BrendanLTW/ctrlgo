import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('en')];

  /// No description provided for @tabExplore.
  ///
  /// In en, this message translates to:
  /// **'Explore'**
  String get tabExplore;

  /// No description provided for @tabFriends.
  ///
  /// In en, this message translates to:
  /// **'Friends'**
  String get tabFriends;

  /// No description provided for @tabSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get tabSaved;

  /// No description provided for @tabProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get tabProfile;

  /// No description provided for @mainNavigation.
  ///
  /// In en, this message translates to:
  /// **'Main'**
  String get mainNavigation;

  /// No description provided for @getDirections.
  ///
  /// In en, this message translates to:
  /// **'Get directions'**
  String get getDirections;

  /// No description provided for @shareMyLocation.
  ///
  /// In en, this message translates to:
  /// **'Share my location'**
  String get shareMyLocation;

  /// No description provided for @addSavedPlace.
  ///
  /// In en, this message translates to:
  /// **'Add a saved place'**
  String get addSavedPlace;

  /// No description provided for @locationAskTitle.
  ///
  /// In en, this message translates to:
  /// **'See where you are'**
  String get locationAskTitle;

  /// No description provided for @locationAskBody.
  ///
  /// In en, this message translates to:
  /// **'ctrlGo uses your location to show where you are and give turn-by-turn directions. It is only shared with friends when you choose.'**
  String get locationAskBody;

  /// No description provided for @locationAskContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get locationAskContinue;

  /// No description provided for @locationOffTitle.
  ///
  /// In en, this message translates to:
  /// **'Location is turned off'**
  String get locationOffTitle;

  /// No description provided for @locationOffBody.
  ///
  /// In en, this message translates to:
  /// **'ctrlGo needs your location to show where you are and give turn-by-turn directions. It is only shared with friends when you choose.'**
  String get locationOffBody;

  /// No description provided for @locationSettingsPathAndroid.
  ///
  /// In en, this message translates to:
  /// **'Settings › Apps › ctrlGo › Permissions › Location › '**
  String get locationSettingsPathAndroid;

  /// No description provided for @locationSettingsValueAndroid.
  ///
  /// In en, this message translates to:
  /// **'Allow only while using the app'**
  String get locationSettingsValueAndroid;

  /// No description provided for @locationSettingsPathIos.
  ///
  /// In en, this message translates to:
  /// **'Settings › ctrlGo › Location › '**
  String get locationSettingsPathIos;

  /// No description provided for @locationSettingsValueIos.
  ///
  /// In en, this message translates to:
  /// **'While Using the App'**
  String get locationSettingsValueIos;

  /// No description provided for @openSettings.
  ///
  /// In en, this message translates to:
  /// **'Open Settings'**
  String get openSettings;

  /// No description provided for @searchWithoutLocation.
  ///
  /// In en, this message translates to:
  /// **'Search without location'**
  String get searchWithoutLocation;

  /// No description provided for @whereTo.
  ///
  /// In en, this message translates to:
  /// **'Where to?'**
  String get whereTo;

  /// No description provided for @voiceSearch.
  ///
  /// In en, this message translates to:
  /// **'Voice search'**
  String get voiceSearch;

  /// No description provided for @chipHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get chipHome;

  /// No description provided for @chipWork.
  ///
  /// In en, this message translates to:
  /// **'Work'**
  String get chipWork;

  /// No description provided for @mapLayers.
  ///
  /// In en, this message translates to:
  /// **'Show traffic'**
  String get mapLayers;

  /// No description provided for @recentre.
  ///
  /// In en, this message translates to:
  /// **'Centre on your location'**
  String get recentre;

  /// No description provided for @yourLocation.
  ///
  /// In en, this message translates to:
  /// **'Your location'**
  String get yourLocation;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Search places, addresses'**
  String get searchHint;

  /// No description provided for @clearSearch.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get clearSearch;

  /// No description provided for @suggestions.
  ///
  /// In en, this message translates to:
  /// **'Suggestions'**
  String get suggestions;

  /// No description provided for @loadingSuggestions.
  ///
  /// In en, this message translates to:
  /// **'Loading suggestions'**
  String get loadingSuggestions;

  /// No description provided for @noPlacesMatch.
  ///
  /// In en, this message translates to:
  /// **'No places match that'**
  String get noPlacesMatch;

  /// No description provided for @suggestionsFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load suggestions. Saved places still work.'**
  String get suggestionsFailed;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgain;

  /// No description provided for @placeTypeMall.
  ///
  /// In en, this message translates to:
  /// **'Shopping mall'**
  String get placeTypeMall;

  /// No description provided for @placeTypePark.
  ///
  /// In en, this message translates to:
  /// **'Park'**
  String get placeTypePark;

  /// No description provided for @placeTypeStation.
  ///
  /// In en, this message translates to:
  /// **'Station'**
  String get placeTypeStation;

  /// No description provided for @placeTypeRestaurant.
  ///
  /// In en, this message translates to:
  /// **'Restaurant'**
  String get placeTypeRestaurant;

  /// No description provided for @placeTypeCafe.
  ///
  /// In en, this message translates to:
  /// **'Café'**
  String get placeTypeCafe;

  /// No description provided for @recent.
  ///
  /// In en, this message translates to:
  /// **'Recent'**
  String get recent;

  /// No description provided for @clear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// No description provided for @clearRecents.
  ///
  /// In en, this message translates to:
  /// **'Clear recent searches'**
  String get clearRecents;

  /// No description provided for @searchEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Check the spelling, use fewer words, or search a nearby landmark or street.'**
  String get searchEmptyBody;

  /// No description provided for @tryLabel.
  ///
  /// In en, this message translates to:
  /// **'Try'**
  String get tryLabel;

  /// No description provided for @dropPin.
  ///
  /// In en, this message translates to:
  /// **'Drop a pin instead'**
  String get dropPin;

  /// No description provided for @dropPinSub.
  ///
  /// In en, this message translates to:
  /// **'Pick the spot on the map and save it'**
  String get dropPinSub;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'today'**
  String get today;

  /// No description provided for @yesterday.
  ///
  /// In en, this message translates to:
  /// **'yesterday'**
  String get yesterday;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @favouritesCount.
  ///
  /// In en, this message translates to:
  /// **'Favourites · {count}'**
  String favouritesCount(int count);

  /// No description provided for @addHome.
  ///
  /// In en, this message translates to:
  /// **'Add your home'**
  String get addHome;

  /// No description provided for @addWork.
  ///
  /// In en, this message translates to:
  /// **'Add your work'**
  String get addWork;

  /// No description provided for @noFavourites.
  ///
  /// In en, this message translates to:
  /// **'Places you save show up here.'**
  String get noFavourites;

  /// No description provided for @removedPlace.
  ///
  /// In en, this message translates to:
  /// **'Removed “{name}”'**
  String removedPlace(String name);

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @removePlace.
  ///
  /// In en, this message translates to:
  /// **'Remove {name}'**
  String removePlace(String name);

  /// No description provided for @placeOptions.
  ///
  /// In en, this message translates to:
  /// **'Edit {name}'**
  String placeOptions(String name);

  /// No description provided for @travelTime.
  ///
  /// In en, this message translates to:
  /// **'{time} away'**
  String travelTime(String time);

  /// No description provided for @editPlace.
  ///
  /// In en, this message translates to:
  /// **'Edit place'**
  String get editPlace;

  /// No description provided for @newPlace.
  ///
  /// In en, this message translates to:
  /// **'New place'**
  String get newPlace;

  /// No description provided for @adjustPin.
  ///
  /// In en, this message translates to:
  /// **'Adjust pin'**
  String get adjustPin;

  /// No description provided for @nameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get nameLabel;

  /// No description provided for @saveAs.
  ///
  /// In en, this message translates to:
  /// **'Save as'**
  String get saveAs;

  /// No description provided for @kindHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get kindHome;

  /// No description provided for @kindWork.
  ///
  /// In en, this message translates to:
  /// **'Work'**
  String get kindWork;

  /// No description provided for @kindFavourite.
  ///
  /// In en, this message translates to:
  /// **'Favourite'**
  String get kindFavourite;

  /// No description provided for @kindCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get kindCustom;

  /// No description provided for @replacesUnique.
  ///
  /// In en, this message translates to:
  /// **'Replaces “{name}”, which moves to your favourites.'**
  String replacesUnique(String name);

  /// No description provided for @iconColour.
  ///
  /// In en, this message translates to:
  /// **'Icon colour'**
  String get iconColour;

  /// No description provided for @toneOrange.
  ///
  /// In en, this message translates to:
  /// **'Orange'**
  String get toneOrange;

  /// No description provided for @toneYellow.
  ///
  /// In en, this message translates to:
  /// **'Yellow'**
  String get toneYellow;

  /// No description provided for @toneGreen.
  ///
  /// In en, this message translates to:
  /// **'Green'**
  String get toneGreen;

  /// No description provided for @toneBlue.
  ///
  /// In en, this message translates to:
  /// **'Blue'**
  String get toneBlue;

  /// No description provided for @tonePink.
  ///
  /// In en, this message translates to:
  /// **'Pink'**
  String get tonePink;

  /// No description provided for @tonePurple.
  ///
  /// In en, this message translates to:
  /// **'Purple'**
  String get tonePurple;

  /// No description provided for @deletePlace.
  ///
  /// In en, this message translates to:
  /// **'Delete place'**
  String get deletePlace;

  /// No description provided for @mapPinPreview.
  ///
  /// In en, this message translates to:
  /// **'Map preview of the saved spot'**
  String get mapPinPreview;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @swapEnds.
  ///
  /// In en, this message translates to:
  /// **'Swap start and destination'**
  String get swapEnds;

  /// No description provided for @travelMode.
  ///
  /// In en, this message translates to:
  /// **'Travel mode'**
  String get travelMode;

  /// No description provided for @modeCar.
  ///
  /// In en, this message translates to:
  /// **'Car'**
  String get modeCar;

  /// No description provided for @modeWalk.
  ///
  /// In en, this message translates to:
  /// **'Walk'**
  String get modeWalk;

  /// No description provided for @fastest.
  ///
  /// In en, this message translates to:
  /// **'Fastest'**
  String get fastest;

  /// No description provided for @slowerBy.
  ///
  /// In en, this message translates to:
  /// **'+{minutes} min'**
  String slowerBy(int minutes);

  /// No description provided for @trafficClear.
  ///
  /// In en, this message translates to:
  /// **'light traffic'**
  String get trafficClear;

  /// No description provided for @trafficModerate.
  ///
  /// In en, this message translates to:
  /// **'moderate traffic'**
  String get trafficModerate;

  /// No description provided for @trafficHeavy.
  ///
  /// In en, this message translates to:
  /// **'heavy traffic'**
  String get trafficHeavy;

  /// No description provided for @routeLabel.
  ///
  /// In en, this message translates to:
  /// **'Route {n}, {time}, {distance}, {traffic}'**
  String routeLabel(int n, String time, String distance, String traffic);

  /// No description provided for @viaRoad.
  ///
  /// In en, this message translates to:
  /// **'via {road}'**
  String viaRoad(String road);

  /// No description provided for @startIn.
  ///
  /// In en, this message translates to:
  /// **'Start · {time}'**
  String startIn(String time);

  /// No description provided for @start.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get start;

  /// No description provided for @shareEta.
  ///
  /// In en, this message translates to:
  /// **'Share ETA with friends'**
  String get shareEta;

  /// No description provided for @findingRoutes.
  ///
  /// In en, this message translates to:
  /// **'Finding the best routes…'**
  String get findingRoutes;

  /// No description provided for @findingYou.
  ///
  /// In en, this message translates to:
  /// **'Finding your location…'**
  String get findingYou;

  /// No description provided for @noRouteTitle.
  ///
  /// In en, this message translates to:
  /// **'Can’t load routes to {name}'**
  String noRouteTitle(String name);

  /// No description provided for @noRouteBody.
  ///
  /// In en, this message translates to:
  /// **'Check your connection and try again. Your saved places and recent searches still work offline.'**
  String get noRouteBody;

  /// No description provided for @noRoutesFound.
  ///
  /// In en, this message translates to:
  /// **'No routes to {name}'**
  String noRoutesFound(String name);

  /// No description provided for @noRoutesFoundBody.
  ///
  /// In en, this message translates to:
  /// **'Try another way of getting there, or a nearby place.'**
  String get noRoutesFoundBody;

  /// No description provided for @routeMap.
  ///
  /// In en, this message translates to:
  /// **'Map with route options to {name}'**
  String routeMap(String name);

  /// No description provided for @arrival.
  ///
  /// In en, this message translates to:
  /// **'arrival'**
  String get arrival;

  /// No description provided for @thenLabel.
  ///
  /// In en, this message translates to:
  /// **'Then'**
  String get thenLabel;

  /// No description provided for @endNavigation.
  ///
  /// In en, this message translates to:
  /// **'End'**
  String get endNavigation;

  /// No description provided for @routeOverview.
  ///
  /// In en, this message translates to:
  /// **'Route overview'**
  String get routeOverview;

  /// No description provided for @kmh.
  ///
  /// In en, this message translates to:
  /// **'km/h'**
  String get kmh;

  /// No description provided for @speedNow.
  ///
  /// In en, this message translates to:
  /// **'{speed} kilometres an hour'**
  String speedNow(int speed);

  /// No description provided for @speedLimit.
  ///
  /// In en, this message translates to:
  /// **'Speed limit {limit}'**
  String speedLimit(int limit);

  /// No description provided for @arriveAt.
  ///
  /// In en, this message translates to:
  /// **'Arrive at {name}'**
  String arriveAt(String name);

  /// No description provided for @maneuverStraight.
  ///
  /// In en, this message translates to:
  /// **'Continue straight'**
  String get maneuverStraight;

  /// No description provided for @maneuverLeft.
  ///
  /// In en, this message translates to:
  /// **'Turn left'**
  String get maneuverLeft;

  /// No description provided for @maneuverRight.
  ///
  /// In en, this message translates to:
  /// **'Turn right'**
  String get maneuverRight;

  /// No description provided for @maneuverKeepLeft.
  ///
  /// In en, this message translates to:
  /// **'Keep left'**
  String get maneuverKeepLeft;

  /// No description provided for @maneuverKeepRight.
  ///
  /// In en, this message translates to:
  /// **'Keep right'**
  String get maneuverKeepRight;

  /// No description provided for @maneuverUTurn.
  ///
  /// In en, this message translates to:
  /// **'Make a U-turn'**
  String get maneuverUTurn;

  /// No description provided for @maneuverRoundabout.
  ///
  /// In en, this message translates to:
  /// **'Take the roundabout'**
  String get maneuverRoundabout;

  /// No description provided for @waitingForGps.
  ///
  /// In en, this message translates to:
  /// **'Waiting for GPS…'**
  String get waitingForGps;

  /// No description provided for @turnIn.
  ///
  /// In en, this message translates to:
  /// **'In {distance}, {instruction}'**
  String turnIn(String distance, String instruction);

  /// No description provided for @navigatingTo.
  ///
  /// In en, this message translates to:
  /// **'Navigating to {name}'**
  String navigatingTo(String name);

  /// No description provided for @voiceIn.
  ///
  /// In en, this message translates to:
  /// **'In {distance}, {instruction}'**
  String voiceIn(String distance, String instruction);

  /// No description provided for @voiceMetres.
  ///
  /// In en, this message translates to:
  /// **'{metres} metres'**
  String voiceMetres(int metres);

  /// No description provided for @voiceArrived.
  ///
  /// In en, this message translates to:
  /// **'You\'ve arrived at {name}'**
  String voiceArrived(String name);

  /// No description provided for @voiceOnMute.
  ///
  /// In en, this message translates to:
  /// **'Voice guidance on, mute'**
  String get voiceOnMute;

  /// No description provided for @voiceOffUnmute.
  ///
  /// In en, this message translates to:
  /// **'Voice guidance off, turn on'**
  String get voiceOffUnmute;

  /// No description provided for @slowDown.
  ///
  /// In en, this message translates to:
  /// **'Slow down'**
  String get slowDown;

  /// No description provided for @speedingLabel.
  ///
  /// In en, this message translates to:
  /// **'Slow down: {speed} kilometres an hour, limit {limit}'**
  String speedingLabel(int speed, int limit);

  /// No description provided for @rerouting.
  ///
  /// In en, this message translates to:
  /// **'Rerouting…'**
  String get rerouting;

  /// No description provided for @missedTurnOnto.
  ///
  /// In en, this message translates to:
  /// **'You missed the turn onto {road}'**
  String missedTurnOnto(String road);

  /// No description provided for @leftRoute.
  ///
  /// In en, this message translates to:
  /// **'You left the route'**
  String get leftRoute;

  /// No description provided for @newRoute.
  ///
  /// In en, this message translates to:
  /// **'New route · {change}'**
  String newRoute(String change);

  /// No description provided for @minutesLonger.
  ///
  /// In en, this message translates to:
  /// **'+{minutes} min'**
  String minutesLonger(int minutes);

  /// No description provided for @minutesShorter.
  ///
  /// In en, this message translates to:
  /// **'−{minutes} min'**
  String minutesShorter(int minutes);

  /// No description provided for @sameTime.
  ///
  /// In en, this message translates to:
  /// **'same time'**
  String get sameTime;

  /// No description provided for @newRouteDetail.
  ///
  /// In en, this message translates to:
  /// **'Via {road} · arrive {time}'**
  String newRouteDetail(String road, String time);

  /// No description provided for @arriveTime.
  ///
  /// In en, this message translates to:
  /// **'Arrive {time}'**
  String arriveTime(String time);

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @voiceNewRouteLonger.
  ///
  /// In en, this message translates to:
  /// **'New route. {minutes, plural, =1{1 minute} other{{minutes} minutes}} longer.'**
  String voiceNewRouteLonger(int minutes);

  /// No description provided for @voiceNewRouteShorter.
  ///
  /// In en, this message translates to:
  /// **'New route. {minutes, plural, =1{1 minute} other{{minutes} minutes}} shorter.'**
  String voiceNewRouteShorter(int minutes);

  /// No description provided for @voiceNewRouteSame.
  ///
  /// In en, this message translates to:
  /// **'New route. About the same time.'**
  String get voiceNewRouteSame;

  /// No description provided for @youveArrived.
  ///
  /// In en, this message translates to:
  /// **'You’ve arrived'**
  String get youveArrived;

  /// No description provided for @statTime.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get statTime;

  /// No description provided for @statDistance.
  ///
  /// In en, this message translates to:
  /// **'Distance'**
  String get statDistance;

  /// No description provided for @statArrived.
  ///
  /// In en, this message translates to:
  /// **'Arrived'**
  String get statArrived;

  /// No description provided for @parkingNearby.
  ///
  /// In en, this message translates to:
  /// **'Parking nearby'**
  String get parkingNearby;

  /// No description provided for @parkingDetail.
  ///
  /// In en, this message translates to:
  /// **'{name} · {minutes} min walk'**
  String parkingDetail(String name, int minutes);

  /// No description provided for @savePlace.
  ///
  /// In en, this message translates to:
  /// **'Save place'**
  String get savePlace;

  /// No description provided for @signInTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to share with friends'**
  String get signInTitle;

  /// No description provided for @signInBody.
  ///
  /// In en, this message translates to:
  /// **'An account lets friends find you, and see where you are only when you choose to share.'**
  String get signInBody;

  /// No description provided for @continueWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get continueWithGoogle;

  /// No description provided for @continueWithApple.
  ///
  /// In en, this message translates to:
  /// **'Continue with Apple'**
  String get continueWithApple;

  /// No description provided for @testSignIn.
  ///
  /// In en, this message translates to:
  /// **'Test sign-in (emulator)'**
  String get testSignIn;

  /// No description provided for @testName.
  ///
  /// In en, this message translates to:
  /// **'Test name'**
  String get testName;

  /// No description provided for @accountsUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Accounts aren\'t set up in this build yet. Maps, search and navigation still work.'**
  String get accountsUnavailable;

  /// No description provided for @signInFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t sign in. Check your connection and try again.'**
  String get signInFailed;

  /// No description provided for @chooseUsername.
  ///
  /// In en, this message translates to:
  /// **'Choose a username'**
  String get chooseUsername;

  /// No description provided for @usernameBody.
  ///
  /// In en, this message translates to:
  /// **'Friends add you by this name.'**
  String get usernameBody;

  /// No description provided for @usernameRules.
  ///
  /// In en, this message translates to:
  /// **'3–20 characters: letters, numbers, dots and underscores'**
  String get usernameRules;

  /// No description provided for @usernameTooShort.
  ///
  /// In en, this message translates to:
  /// **'At least 3 characters'**
  String get usernameTooShort;

  /// No description provided for @usernameTooLong.
  ///
  /// In en, this message translates to:
  /// **'At most 20 characters'**
  String get usernameTooLong;

  /// No description provided for @usernameBadCharacters.
  ///
  /// In en, this message translates to:
  /// **'Only letters, numbers, dots and underscores'**
  String get usernameBadCharacters;

  /// No description provided for @usernameTaken.
  ///
  /// In en, this message translates to:
  /// **'That one\'s taken'**
  String get usernameTaken;

  /// No description provided for @usernameChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking…'**
  String get usernameChecking;

  /// No description provided for @usernameAvailable.
  ///
  /// In en, this message translates to:
  /// **'@{name} is available'**
  String usernameAvailable(String name);

  /// No description provided for @continueLabel.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueLabel;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signIn;

  /// No description provided for @signInCardBody.
  ///
  /// In en, this message translates to:
  /// **'Find friends and share your location'**
  String get signInCardBody;

  /// No description provided for @finishAccount.
  ///
  /// In en, this message translates to:
  /// **'Choose your username'**
  String get finishAccount;

  /// No description provided for @finishAccountBody.
  ///
  /// In en, this message translates to:
  /// **'One step left to finish your account'**
  String get finishAccountBody;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @atUsername.
  ///
  /// In en, this message translates to:
  /// **'@{name}'**
  String atUsername(String name);

  /// No description provided for @friendsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Find your people'**
  String get friendsEmptyTitle;

  /// No description provided for @friendsEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Add friends and family to see each other on the map and know when someone’s on the way.'**
  String get friendsEmptyBody;

  /// No description provided for @friendsPointChooseTitle.
  ///
  /// In en, this message translates to:
  /// **'You choose who and how long'**
  String get friendsPointChooseTitle;

  /// No description provided for @friendsPointChooseBody.
  ///
  /// In en, this message translates to:
  /// **'Share for 15 minutes, until tonight, or not at all.'**
  String get friendsPointChooseBody;

  /// No description provided for @friendsPointEtaTitle.
  ///
  /// In en, this message translates to:
  /// **'See ETAs, not just dots'**
  String get friendsPointEtaTitle;

  /// No description provided for @friendsPointEtaBody.
  ///
  /// In en, this message translates to:
  /// **'Know how far away someone is and when they’ll arrive.'**
  String get friendsPointEtaBody;

  /// No description provided for @friendsPointStopTitle.
  ///
  /// In en, this message translates to:
  /// **'Stop any time'**
  String get friendsPointStopTitle;

  /// No description provided for @friendsPointStopBody.
  ///
  /// In en, this message translates to:
  /// **'One tap ends sharing for everyone.'**
  String get friendsPointStopBody;

  /// No description provided for @addFriends.
  ///
  /// In en, this message translates to:
  /// **'Add friends'**
  String get addFriends;

  /// No description provided for @inviteWithLink.
  ///
  /// In en, this message translates to:
  /// **'Invite with a link'**
  String get inviteWithLink;

  /// No description provided for @friendsSignInTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to add friends'**
  String get friendsSignInTitle;

  /// No description provided for @addFriend.
  ///
  /// In en, this message translates to:
  /// **'Add friend'**
  String get addFriend;

  /// No description provided for @requestsSection.
  ///
  /// In en, this message translates to:
  /// **'Requests'**
  String get requestsSection;

  /// No description provided for @sentSection.
  ///
  /// In en, this message translates to:
  /// **'Sent'**
  String get sentSection;

  /// No description provided for @friendsSection.
  ///
  /// In en, this message translates to:
  /// **'Friends · {count}'**
  String friendsSection(int count);

  /// No description provided for @accept.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get accept;

  /// No description provided for @decline.
  ///
  /// In en, this message translates to:
  /// **'Decline'**
  String get decline;

  /// No description provided for @acceptFrom.
  ///
  /// In en, this message translates to:
  /// **'Accept {name}'**
  String acceptFrom(String name);

  /// No description provided for @declineFrom.
  ///
  /// In en, this message translates to:
  /// **'Decline {name}'**
  String declineFrom(String name);

  /// No description provided for @cancelRequest.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancelRequest;

  /// No description provided for @cancelRequestTo.
  ///
  /// In en, this message translates to:
  /// **'Cancel request to {name}'**
  String cancelRequestTo(String name);

  /// No description provided for @findByUsername.
  ///
  /// In en, this message translates to:
  /// **'@username'**
  String get findByUsername;

  /// No description provided for @findByUsernameLabel.
  ///
  /// In en, this message translates to:
  /// **'Find by username'**
  String get findByUsernameLabel;

  /// No description provided for @noUserFound.
  ///
  /// In en, this message translates to:
  /// **'No one with that username'**
  String get noUserFound;

  /// No description provided for @yourCtrlGoId.
  ///
  /// In en, this message translates to:
  /// **'Your ctrlGo ID'**
  String get yourCtrlGoId;

  /// No description provided for @letFriendScan.
  ///
  /// In en, this message translates to:
  /// **'Let a friend scan your code'**
  String get letFriendScan;

  /// No description provided for @showMyCode.
  ///
  /// In en, this message translates to:
  /// **'Show my code'**
  String get showMyCode;

  /// No description provided for @scanCode.
  ///
  /// In en, this message translates to:
  /// **'Scan code'**
  String get scanCode;

  /// No description provided for @inviteLink.
  ///
  /// In en, this message translates to:
  /// **'Invite link'**
  String get inviteLink;

  /// No description provided for @inviteMessage.
  ///
  /// In en, this message translates to:
  /// **'Add me on ctrlGo: {link}'**
  String inviteMessage(String link);

  /// No description provided for @addFriendHelp.
  ///
  /// In en, this message translates to:
  /// **'Friends only see your location when you choose to share it. Adding someone shares nothing by itself.'**
  String get addFriendHelp;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @requested.
  ///
  /// In en, this message translates to:
  /// **'Requested'**
  String get requested;

  /// No description provided for @alreadyFriends.
  ///
  /// In en, this message translates to:
  /// **'Friends'**
  String get alreadyFriends;

  /// No description provided for @you.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get you;

  /// No description provided for @scanTitle.
  ///
  /// In en, this message translates to:
  /// **'Scan a ctrlGo code'**
  String get scanTitle;

  /// No description provided for @scanHint.
  ///
  /// In en, this message translates to:
  /// **'Point at a friend’s code'**
  String get scanHint;

  /// No description provided for @notACtrlGoCode.
  ///
  /// In en, this message translates to:
  /// **'That’s not a ctrlGo code'**
  String get notACtrlGoCode;

  /// No description provided for @friendsSince.
  ///
  /// In en, this message translates to:
  /// **'@{username} · friends since {date}'**
  String friendsSince(String username, DateTime date);

  /// No description provided for @removeFriend.
  ///
  /// In en, this message translates to:
  /// **'Remove friend'**
  String get removeFriend;

  /// No description provided for @blockName.
  ///
  /// In en, this message translates to:
  /// **'Block {name}'**
  String blockName(String name);

  /// No description provided for @removeTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove {name}?'**
  String removeTitle(String name);

  /// No description provided for @removeBody.
  ///
  /// In en, this message translates to:
  /// **'You’ll stop seeing each other’s location and leave any shared groups. You can add each other again later.'**
  String get removeBody;

  /// No description provided for @remove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get remove;

  /// No description provided for @blockTitle.
  ///
  /// In en, this message translates to:
  /// **'Block {name}?'**
  String blockTitle(String name);

  /// No description provided for @blockBody.
  ///
  /// In en, this message translates to:
  /// **'They won’t be able to find you, see your location or invite you to groups. We won’t tell them.'**
  String get blockBody;

  /// No description provided for @block.
  ///
  /// In en, this message translates to:
  /// **'Block'**
  String get block;

  /// No description provided for @friendOptions.
  ///
  /// In en, this message translates to:
  /// **'{name}, friend settings'**
  String friendOptions(String name);

  /// No description provided for @somethingWentWrong.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Try again.'**
  String get somethingWentWrong;

  /// No description provided for @shareMyLocationTitle.
  ///
  /// In en, this message translates to:
  /// **'Share my location'**
  String get shareMyLocationTitle;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @forHowLong.
  ///
  /// In en, this message translates to:
  /// **'For how long'**
  String get forHowLong;

  /// No description provided for @duration15.
  ///
  /// In en, this message translates to:
  /// **'15 min'**
  String get duration15;

  /// No description provided for @duration1h.
  ///
  /// In en, this message translates to:
  /// **'1 hour'**
  String get duration1h;

  /// No description provided for @durationToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get durationToday;

  /// No description provided for @durationAlways.
  ///
  /// In en, this message translates to:
  /// **'Always'**
  String get durationAlways;

  /// No description provided for @untilTime.
  ///
  /// In en, this message translates to:
  /// **'til {time}'**
  String untilTime(String time);

  /// No description provided for @for24Hours.
  ///
  /// In en, this message translates to:
  /// **'24 h, renewable'**
  String get for24Hours;

  /// No description provided for @whatTheySee.
  ///
  /// In en, this message translates to:
  /// **'What they see'**
  String get whatTheySee;

  /// No description provided for @liveLocation.
  ///
  /// In en, this message translates to:
  /// **'Live location'**
  String get liveLocation;

  /// No description provided for @etaOnly.
  ///
  /// In en, this message translates to:
  /// **'ETA only'**
  String get etaOnly;

  /// No description provided for @shareWith.
  ///
  /// In en, this message translates to:
  /// **'With'**
  String get shareWith;

  /// No description provided for @selectedCount.
  ///
  /// In en, this message translates to:
  /// **'{count} selected'**
  String selectedCount(int count);

  /// No description provided for @shareStopsAt.
  ///
  /// In en, this message translates to:
  /// **'Sharing stops by itself at {time}. You can stop it any time from Friends.'**
  String shareStopsAt(String time);

  /// No description provided for @shareAlwaysNote.
  ///
  /// In en, this message translates to:
  /// **'Sharing stops after 24 hours unless you keep it going. You can stop it any time from Friends.'**
  String get shareAlwaysNote;

  /// No description provided for @pickSomeone.
  ///
  /// In en, this message translates to:
  /// **'Pick at least one person'**
  String get pickSomeone;

  /// No description provided for @shareWithCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Share with 1 person} other{Share with {count} people}}'**
  String shareWithCount(int count);

  /// No description provided for @youreSharing.
  ///
  /// In en, this message translates to:
  /// **'You’re sharing your location'**
  String get youreSharing;

  /// No description provided for @sharingVisibleUntil.
  ///
  /// In en, this message translates to:
  /// **'{what} is visible to {who} until {time}.'**
  String sharingVisibleUntil(String what, String who, String time);

  /// No description provided for @yourEta.
  ///
  /// In en, this message translates to:
  /// **'Your ETA'**
  String get yourEta;

  /// No description provided for @andJoin.
  ///
  /// In en, this message translates to:
  /// **'{first} and {last}'**
  String andJoin(String first, String last);

  /// No description provided for @keepSharing.
  ///
  /// In en, this message translates to:
  /// **'Keep sharing 24 more hours'**
  String get keepSharing;

  /// No description provided for @stopSharingNow.
  ///
  /// In en, this message translates to:
  /// **'Stop sharing now'**
  String get stopSharingNow;

  /// No description provided for @noFriendsToShare.
  ///
  /// In en, this message translates to:
  /// **'Add a friend first, then you can share with them.'**
  String get noFriendsToShare;

  /// No description provided for @friendSelected.
  ///
  /// In en, this message translates to:
  /// **'{name}, selected'**
  String friendSelected(String name);

  /// No description provided for @sharingNotificationTitle.
  ///
  /// In en, this message translates to:
  /// **'Sharing your location'**
  String get sharingNotificationTitle;

  /// No description provided for @sharingNotificationText.
  ///
  /// In en, this message translates to:
  /// **'ctrlGo is sharing your location until you stop. Open to stop.'**
  String get sharingNotificationText;

  /// No description provided for @sharingWithYouSection.
  ///
  /// In en, this message translates to:
  /// **'Sharing with you · {count}'**
  String sharingWithYouSection(int count);

  /// No description provided for @notSharingSection.
  ///
  /// In en, this message translates to:
  /// **'Not sharing'**
  String get notSharingSection;

  /// No description provided for @updatedNow.
  ///
  /// In en, this message translates to:
  /// **'Updated now'**
  String get updatedNow;

  /// No description provided for @updatedAgo.
  ///
  /// In en, this message translates to:
  /// **'Updated {age} ago'**
  String updatedAgo(String age);

  /// No description provided for @sharingEtaOnly.
  ///
  /// In en, this message translates to:
  /// **'Sharing ETA only'**
  String get sharingEtaOnly;

  /// No description provided for @waitingForLocation.
  ///
  /// In en, this message translates to:
  /// **'Waiting for location'**
  String get waitingForLocation;

  /// No description provided for @friendLiveLabel.
  ///
  /// In en, this message translates to:
  /// **'{name}, sharing live, {status}'**
  String friendLiveLabel(String name, String status);

  /// No description provided for @friendStaleLabel.
  ///
  /// In en, this message translates to:
  /// **'{name}, last seen, {status}'**
  String friendStaleLabel(String name, String status);

  /// No description provided for @friendsOnMap.
  ///
  /// In en, this message translates to:
  /// **'Friends on the map'**
  String get friendsOnMap;

  /// No description provided for @friendsSharingLive.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Nobody is sharing live} =1{1 friend sharing live} other{{count} friends sharing live}}'**
  String friendsSharingLive(int count);

  /// No description provided for @backToFriends.
  ///
  /// In en, this message translates to:
  /// **'Back to friends'**
  String get backToFriends;

  /// No description provided for @showEveryone.
  ///
  /// In en, this message translates to:
  /// **'Show everyone'**
  String get showEveryone;

  /// No description provided for @fromYou.
  ///
  /// In en, this message translates to:
  /// **'from you'**
  String get fromYou;

  /// No description provided for @movingAt.
  ///
  /// In en, this message translates to:
  /// **'Moving · {speed} km/h'**
  String movingAt(int speed);

  /// No description provided for @still.
  ///
  /// In en, this message translates to:
  /// **'Still'**
  String get still;

  /// No description provided for @driveTime.
  ///
  /// In en, this message translates to:
  /// **'{time} drive'**
  String driveTime(String time);

  /// No description provided for @batteryPercent.
  ///
  /// In en, this message translates to:
  /// **'{percent}%'**
  String batteryPercent(int percent);

  /// No description provided for @batteryLabel.
  ///
  /// In en, this message translates to:
  /// **'Battery {percent}%'**
  String batteryLabel(int percent);

  /// No description provided for @directions.
  ///
  /// In en, this message translates to:
  /// **'Directions'**
  String get directions;

  /// No description provided for @notifyMe.
  ///
  /// In en, this message translates to:
  /// **'Notify me'**
  String get notifyMe;

  /// No description provided for @notifying.
  ///
  /// In en, this message translates to:
  /// **'Notifying'**
  String get notifying;

  /// No description provided for @youreSharingLeft.
  ///
  /// In en, this message translates to:
  /// **'You’re sharing · {time} left'**
  String youreSharingLeft(String time);

  /// No description provided for @manage.
  ///
  /// In en, this message translates to:
  /// **'Manage'**
  String get manage;

  /// No description provided for @friendPinLabel.
  ///
  /// In en, this message translates to:
  /// **'{name}, {status}'**
  String friendPinLabel(String name, String status);

  /// No description provided for @nobodySharingLive.
  ///
  /// In en, this message translates to:
  /// **'When friends share their live location with you, they’ll show here.'**
  String get nobodySharingLive;

  /// No description provided for @mapNeedsKey.
  ///
  /// In en, this message translates to:
  /// **'The map needs a Google Maps key. Add one to env.json and run with --dart-define-from-file=env.json (README › Setup).'**
  String get mapNeedsKey;

  /// No description provided for @sharingLiveWith.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Sharing live with 1} other{Sharing live with {count}}}'**
  String sharingLiveWith(int count);

  /// No description provided for @sharingEtaWith.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Sharing your ETA with 1} other{Sharing your ETA with {count}}}'**
  String sharingEtaWith(int count);

  /// No description provided for @namesUntil.
  ///
  /// In en, this message translates to:
  /// **'{names} · until {time}'**
  String namesUntil(String names, String time);

  /// No description provided for @stop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get stop;

  /// No description provided for @stopSharing.
  ///
  /// In en, this message translates to:
  /// **'Stop sharing'**
  String get stopSharing;

  /// No description provided for @notSharingTitle.
  ///
  /// In en, this message translates to:
  /// **'Not sharing your location'**
  String get notSharingTitle;

  /// No description provided for @notSharingBody.
  ///
  /// In en, this message translates to:
  /// **'Only you can see where you are'**
  String get notSharingBody;

  /// No description provided for @share.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get share;

  /// No description provided for @sharingStopped.
  ///
  /// In en, this message translates to:
  /// **'Location sharing stopped'**
  String get sharingStopped;

  /// No description provided for @sharingLiveShort.
  ///
  /// In en, this message translates to:
  /// **'Sharing live'**
  String get sharingLiveShort;

  /// No description provided for @sharingEtaShort.
  ///
  /// In en, this message translates to:
  /// **'Sharing ETA'**
  String get sharingEtaShort;

  /// No description provided for @privacyTitle.
  ///
  /// In en, this message translates to:
  /// **'Privacy & location'**
  String get privacyTitle;

  /// No description provided for @privacyRowBody.
  ///
  /// In en, this message translates to:
  /// **'Who sees you, permission, history'**
  String get privacyRowBody;

  /// No description provided for @endsAt.
  ///
  /// In en, this message translates to:
  /// **'Ends automatically at {time}'**
  String endsAt(String time);

  /// No description provided for @stopAll.
  ///
  /// In en, this message translates to:
  /// **'Stop all'**
  String get stopAll;

  /// No description provided for @stopAllLabel.
  ///
  /// In en, this message translates to:
  /// **'Stop sharing with everyone'**
  String get stopAllLabel;

  /// No description provided for @noOneCanSeeYou.
  ///
  /// In en, this message translates to:
  /// **'No one can see you'**
  String get noOneCanSeeYou;

  /// No description provided for @noOneCanSeeYouBody.
  ///
  /// In en, this message translates to:
  /// **'Only you can see where you are'**
  String get noOneCanSeeYouBody;

  /// No description provided for @whoCanSee.
  ///
  /// In en, this message translates to:
  /// **'Who can see your location'**
  String get whoCanSee;

  /// No description provided for @liveUntil.
  ///
  /// In en, this message translates to:
  /// **'Live · until {time}'**
  String liveUntil(String time);

  /// No description provided for @etaUntil.
  ///
  /// In en, this message translates to:
  /// **'ETA · until {time}'**
  String etaUntil(String time);

  /// No description provided for @notSharingShort.
  ///
  /// In en, this message translates to:
  /// **'Not sharing'**
  String get notSharingShort;

  /// No description provided for @shareWithName.
  ///
  /// In en, this message translates to:
  /// **'Share with {name}'**
  String shareWithName(String name);

  /// No description provided for @locationPermission.
  ///
  /// In en, this message translates to:
  /// **'Location permission'**
  String get locationPermission;

  /// No description provided for @permissionAlways.
  ///
  /// In en, this message translates to:
  /// **'Always'**
  String get permissionAlways;

  /// No description provided for @permissionAlwaysBody.
  ///
  /// In en, this message translates to:
  /// **'Friends see you even when the app is closed'**
  String get permissionAlwaysBody;

  /// No description provided for @permissionWhileUsing.
  ///
  /// In en, this message translates to:
  /// **'While using the app'**
  String get permissionWhileUsing;

  /// No description provided for @permissionWhileUsingBody.
  ///
  /// In en, this message translates to:
  /// **'Recommended'**
  String get permissionWhileUsingBody;

  /// No description provided for @permissionNever.
  ///
  /// In en, this message translates to:
  /// **'Never'**
  String get permissionNever;

  /// No description provided for @permissionNeverBody.
  ///
  /// In en, this message translates to:
  /// **'Maps and sharing won’t work'**
  String get permissionNeverBody;

  /// No description provided for @permissionAlwaysNote.
  ///
  /// In en, this message translates to:
  /// **'Friends see your live location in the background. Uses a little more battery.'**
  String get permissionAlwaysNote;

  /// No description provided for @permissionWhileUsingNote.
  ///
  /// In en, this message translates to:
  /// **'When ctrlGo is closed, friends see where you last were and when. Choose Always to keep sharing live.'**
  String get permissionWhileUsingNote;

  /// No description provided for @permissionNeverNote.
  ///
  /// In en, this message translates to:
  /// **'ctrlGo can’t show where you are or share your location. You can still search and browse the map.'**
  String get permissionNeverNote;

  /// No description provided for @permissionChangeInSettings.
  ///
  /// In en, this message translates to:
  /// **'Change this in Settings'**
  String get permissionChangeInSettings;

  /// No description provided for @dataSection.
  ///
  /// In en, this message translates to:
  /// **'Data'**
  String get dataSection;

  /// No description provided for @preciseLocation.
  ///
  /// In en, this message translates to:
  /// **'Precise location'**
  String get preciseLocation;

  /// No description provided for @preciseLocationBody.
  ///
  /// In en, this message translates to:
  /// **'Needed for turn-by-turn directions'**
  String get preciseLocationBody;

  /// No description provided for @locationHistory.
  ///
  /// In en, this message translates to:
  /// **'Location history'**
  String get locationHistory;

  /// No description provided for @locationHistoryBody.
  ///
  /// In en, this message translates to:
  /// **'Off · nothing is stored'**
  String get locationHistoryBody;

  /// No description provided for @deleteRecents.
  ///
  /// In en, this message translates to:
  /// **'Delete recent searches'**
  String get deleteRecents;

  /// No description provided for @deleteRecentsTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete recent searches?'**
  String get deleteRecentsTitle;

  /// No description provided for @deleteRecentsBody.
  ///
  /// In en, this message translates to:
  /// **'Your search history on this phone will be cleared. Saved places stay.'**
  String get deleteRecentsBody;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @recentsDeleted.
  ///
  /// In en, this message translates to:
  /// **'Recent searches deleted'**
  String get recentsDeleted;

  /// No description provided for @shareMyEtaTitle.
  ///
  /// In en, this message translates to:
  /// **'Share my ETA'**
  String get shareMyEtaTitle;

  /// No description provided for @untilYouArrive.
  ///
  /// In en, this message translates to:
  /// **'Until you arrive'**
  String get untilYouArrive;

  /// No description provided for @untilYouArriveAt.
  ///
  /// In en, this message translates to:
  /// **'Stops by itself when you arrive at {place}.'**
  String untilYouArriveAt(String place);

  /// No description provided for @sharingVisibleUntilArrive.
  ///
  /// In en, this message translates to:
  /// **'{what} is visible to {who} until you arrive.'**
  String sharingVisibleUntilArrive(String what, String who);

  /// No description provided for @etaToPlace.
  ///
  /// In en, this message translates to:
  /// **'ETA {place} {time}'**
  String etaToPlace(String place, String time);

  /// No description provided for @etaSharingEnded.
  ///
  /// In en, this message translates to:
  /// **'ETA sharing with {who} ended when you arrived. Your live location is no longer shared.'**
  String etaSharingEnded(String who);

  /// No description provided for @modeMotorcycle.
  ///
  /// In en, this message translates to:
  /// **'Motorcycle'**
  String get modeMotorcycle;

  /// No description provided for @routeOptions.
  ///
  /// In en, this message translates to:
  /// **'Route options'**
  String get routeOptions;

  /// No description provided for @vehicle.
  ///
  /// In en, this message translates to:
  /// **'Vehicle'**
  String get vehicle;

  /// No description provided for @avoid.
  ///
  /// In en, this message translates to:
  /// **'Avoid'**
  String get avoid;

  /// No description provided for @avoidTolls.
  ///
  /// In en, this message translates to:
  /// **'Tolls'**
  String get avoidTolls;

  /// No description provided for @avoidTollsBody.
  ///
  /// In en, this message translates to:
  /// **'Best effort: Google can’t always avoid tolls in Malaysia'**
  String get avoidTollsBody;

  /// No description provided for @avoidHighways.
  ///
  /// In en, this message translates to:
  /// **'Highways'**
  String get avoidHighways;

  /// No description provided for @avoidHighwaysBody.
  ///
  /// In en, this message translates to:
  /// **'Uses city roads; usually slower'**
  String get avoidHighwaysBody;

  /// No description provided for @avoidFerries.
  ///
  /// In en, this message translates to:
  /// **'Ferries'**
  String get avoidFerries;

  /// No description provided for @avoidFerriesBody.
  ///
  /// In en, this message translates to:
  /// **'Rare in the Klang Valley'**
  String get avoidFerriesBody;

  /// No description provided for @avoidLabel.
  ///
  /// In en, this message translates to:
  /// **'Avoid {what}'**
  String avoidLabel(String what);

  /// No description provided for @motorcycleNote.
  ///
  /// In en, this message translates to:
  /// **'Motorcycle routes come from Google’s two-wheeler routing, which keeps bikes off roads closed to them.'**
  String get motorcycleNote;

  /// No description provided for @tollsOnTrip.
  ///
  /// In en, this message translates to:
  /// **'Tolls on this trip'**
  String get tollsOnTrip;

  /// No description provided for @routeHasTolls.
  ///
  /// In en, this message translates to:
  /// **'This route uses a toll road'**
  String get routeHasTolls;

  /// No description provided for @routeNoTolls.
  ///
  /// In en, this message translates to:
  /// **'Google shows no toll roads on this route'**
  String get routeNoTolls;

  /// No description provided for @tollsUnknown.
  ///
  /// In en, this message translates to:
  /// **'Pick a driving route to see its tolls'**
  String get tollsUnknown;

  /// No description provided for @tollNote.
  ///
  /// In en, this message translates to:
  /// **'Google doesn’t give toll prices in Malaysia, so ctrlGo shows whether a route has tolls, not how much. Tap Done to recalculate routes.'**
  String get tollNote;

  /// No description provided for @tollsTag.
  ///
  /// In en, this message translates to:
  /// **'Tolls'**
  String get tollsTag;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
