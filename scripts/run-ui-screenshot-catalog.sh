#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
PROFILE="${1:-iphone}"
CATALOG_ARGUMENT="${2:-}"
ATTEMPT_ARGUMENT="${3:-}"
DIAGNOSIS_ARGUMENT="${4:-}"
CORRECTION_ARGUMENT="${5:-}"
RUN_STAMP="$(date -u +%Y%m%dT%H%M%SZ)"
DERIVED_DATA_PATH="${UI_SCREENSHOT_DERIVED_DATA:-$ROOT_DIR/DerivedData/UIScreenshotHarness/$RUN_STAMP}"
RESULT_ROOT="${UI_SCREENSHOT_RESULT_ROOT:-$ROOT_DIR/output/ui-screenshot-harness/$RUN_STAMP-$PROFILE}"
MAX_FOCUSED_RERUNS="${UI_SCREENSHOT_MAX_FOCUSED_RERUNS:-10}"
ATTEMPT_NUMBER="${ATTEMPT_ARGUMENT:-${UI_SCREENSHOT_ATTEMPT_NUMBER:-1}}"
RETRY_DIAGNOSIS="${DIAGNOSIS_ARGUMENT:-${UI_SCREENSHOT_RETRY_DIAGNOSIS:-}}"
RETRY_CORRECTION="${CORRECTION_ARGUMENT:-${UI_SCREENSHOT_RETRY_CORRECTION:-}}"
CONTENT_SIZE="${UI_SCREENSHOT_CONTENT_SIZE:-}"
ORIGINAL_CONTENT_SIZE=""

restore_content_size() {
  if [[ -n "$ORIGINAL_CONTENT_SIZE" && -n "${DEVICE_ID:-}" ]]; then
    xcrun simctl ui "$DEVICE_ID" content_size "$ORIGINAL_CONTENT_SIZE" >/dev/null 2>&1 || true
  fi
}

trap restore_content_size EXIT

if ! [[ "$MAX_FOCUSED_RERUNS" =~ ^[0-9]+$ && "$ATTEMPT_NUMBER" =~ ^[0-9]+$ ]]; then
  echo "Retry limits and attempt numbers must be nonnegative integers." >&2
  exit 64
fi
MAX_ATTEMPTS=$((MAX_FOCUSED_RERUNS + 1))
if (( ATTEMPT_NUMBER < 1 || ATTEMPT_NUMBER > MAX_ATTEMPTS )); then
  echo "Attempt $ATTEMPT_NUMBER exceeds the initial plus $MAX_FOCUSED_RERUNS focused-rerun ceiling." >&2
  exit 64
fi
if (( ATTEMPT_NUMBER > 1 )) && { [[ -z "$RETRY_DIAGNOSIS" ]] || [[ -z "$RETRY_CORRECTION" ]]; }; then
  echo "Attempt $ATTEMPT_NUMBER requires UI_SCREENSHOT_RETRY_DIAGNOSIS and UI_SCREENSHOT_RETRY_CORRECTION." >&2
  exit 64
fi

case "$PROFILE" in
  iphone)
    DEVICE_NAME="${UI_SCREENSHOT_DEVICE_NAME:-iPhone 17}"
    CATALOG="$ROOT_DIR/scripts/ui-screenshot-catalog-iphone.txt"
    ;;
  ipad)
    DEVICE_NAME="${UI_SCREENSHOT_DEVICE_NAME:-iPad Air 11-inch (M4)}"
    CATALOG="$ROOT_DIR/scripts/ui-screenshot-catalog-ipad.txt"
    ;;
  *)
    echo "Usage: $0 [iphone|ipad]" >&2
    exit 64
    ;;
esac

CATALOG="${CATALOG_ARGUMENT:-${UI_SCREENSHOT_CATALOG:-$CATALOG}}"
if [[ ! -f "$CATALOG" ]]; then
  echo "Screenshot catalog not found: $CATALOG" >&2
  exit 66
fi

if [[ -n "${UI_SCREENSHOT_DEVICE_ID:-}" ]]; then
  DEVICE_ID="$UI_SCREENSHOT_DEVICE_ID"
else
  DEVICE_ID="$(
    xcrun simctl list devices available |
      sed -n "s/^[[:space:]]*$DEVICE_NAME (\([0-9A-F-]*\)).*$/\1/p" |
      head -n 1
  )"
fi

if [[ -z "$DEVICE_ID" ]]; then
  echo "No available simulator matched: $DEVICE_NAME" >&2
  exit 69
fi

mkdir -p \
  "$DERIVED_DATA_PATH" \
  "$RESULT_ROOT/results" \
  "$RESULT_ROOT/attachments" \
  "$RESULT_ROOT/stills" \
  "$RESULT_ROOT/logs" \
  "$RESULT_ROOT/failures"
if [[ "${UI_SCREENSHOT_RECORD_VIDEO:-0}" == "1" ]]; then
  mkdir -p "$RESULT_ROOT/videos"
fi

cd "$ROOT_DIR"
bash ./scripts/gen.sh

xcodebuild \
  -workspace UnluckySevens.xcworkspace \
  -scheme UnluckySevens \
  -destination "id=$DEVICE_ID" \
  -derivedDataPath "$DERIVED_DATA_PATH" \
  build-for-testing \
  -quiet

APP_PATH="$DERIVED_DATA_PATH/Build/Products/Debug-iphonesimulator/UnluckySevensApp.app"
XCTESTRUN_PATH="$(find "$DERIVED_DATA_PATH/Build/Products" -name '*.xctestrun' -print -quit)"
if [[ ! -d "$APP_PATH" || -z "$XCTESTRUN_PATH" ]]; then
  echo "Expected app or xctestrun was not produced in $DERIVED_DATA_PATH" >&2
  exit 66
fi

if [[ "${UI_SCREENSHOT_TARGET_ONLY:-0}" == "1" ]]; then
  xcrun simctl shutdown "$DEVICE_ID" >/dev/null 2>&1 || true
else
  xcrun simctl shutdown all >/dev/null 2>&1 || true
fi
xcrun simctl boot "$DEVICE_ID"
xcrun simctl bootstatus "$DEVICE_ID" -b
if [[ -n "$CONTENT_SIZE" ]]; then
  ORIGINAL_CONTENT_SIZE="$(xcrun simctl ui "$DEVICE_ID" content_size)"
  xcrun simctl ui "$DEVICE_ID" content_size "$CONTENT_SIZE"
fi
xcrun simctl uninstall "$DEVICE_ID" me.ksharda.games.unluckysevens >/dev/null 2>&1 || true
xcrun simctl install "$DEVICE_ID" "$APP_PATH"
xcrun simctl terminate "$DEVICE_ID" com.apple.MobileSMS >/dev/null 2>&1 || true
xcrun simctl launch "$DEVICE_ID" com.apple.MobileSMS >/dev/null
sleep 2
xcrun simctl terminate "$DEVICE_ID" com.apple.MobileSMS >/dev/null 2>&1 || true
INSTALLED_APP_PATH="$(xcrun simctl get_app_container "$DEVICE_ID" me.ksharda.games.unluckysevens app)"
BUILT_EXTENSION="$APP_PATH/PlugIns/MessagesExtension.appex/MessagesExtension"
INSTALLED_EXTENSION="$INSTALLED_APP_PATH/PlugIns/MessagesExtension.appex/MessagesExtension"
BUILT_HASH="$(shasum -a 256 "$BUILT_EXTENSION" | awk '{print $1}')"
INSTALLED_HASH="$(shasum -a 256 "$INSTALLED_EXTENSION" | awk '{print $1}')"
if [[ "$BUILT_HASH" != "$INSTALLED_HASH" ]]; then
  echo "Installed extension hash does not match the built extension." >&2
  exit 65
fi

SIMULATOR_DATA_HOME="$(xcrun simctl getenv "$DEVICE_ID" HOME)"
EXTENSION_DATA_CONTAINER=""
for metadata in \
  "$SIMULATOR_DATA_HOME"/Containers/Data/PluginKitPlugin/*/.com.apple.mobile_container_manager.metadata.plist
do
  [[ -f "$metadata" ]] || continue
  METADATA_IDENTIFIER="$(
    /usr/libexec/PlistBuddy -c 'Print :MCMMetadataIdentifier' "$metadata" 2>/dev/null || true
  )"
  if [[ "$METADATA_IDENTIFIER" == "me.ksharda.games.unluckysevens.messagesextension" ]]; then
    EXTENSION_DATA_CONTAINER="$(dirname "$metadata")"
    break
  fi
done
if [[ -z "$EXTENSION_DATA_CONTAINER" ]]; then
  echo "Unable to locate the installed Messages extension data container." >&2
  exit 66
fi
EXTENSION_DEFAULTS_DOMAIN="$EXTENSION_DATA_CONTAINER/Library/Preferences/me.ksharda.games.unluckysevens.messagesextension"

{
  printf 'profile=%s\n' "$PROFILE"
  printf 'device_name=%s\n' "$DEVICE_NAME"
  printf 'device_id=%s\n' "$DEVICE_ID"
  printf 'derived_data=%s\n' "$DERIVED_DATA_PATH"
  printf 'xctestrun=%s\n' "$XCTESTRUN_PATH"
  printf 'catalog=%s\n' "$CATALOG"
  printf 'built_extension_sha256=%s\n' "$BUILT_HASH"
  printf 'installed_extension_sha256=%s\n' "$INSTALLED_HASH"
  printf 'fixture_injection=offline-plugin-container-preferences\n'
  printf 'route_reset=shutdown-target,write-and-verify-preferences,boot-target\n'
  printf 'started_at_utc=%s\n' "$RUN_STAMP"
  printf 'target_only_reset=%s\n' "${UI_SCREENSHOT_TARGET_ONLY:-0}"
  printf 'simulator_reset=shutdown-selected-scope,boot-target,uninstall-app,install-fresh,restart-messages\n'
  printf 'retry_policy=diagnostic-first\n'
  printf 'max_focused_reruns=%s\n' "$MAX_FOCUSED_RERUNS"
  printf 'attempt_number=%s\n' "$ATTEMPT_NUMBER"
  if [[ -n "$CONTENT_SIZE" ]]; then
    printf 'content_size=%s\n' "$CONTENT_SIZE"
    printf 'restored_content_size=%s\n' "$ORIGINAL_CONTENT_SIZE"
  fi
  if (( ATTEMPT_NUMBER > 1 )); then
    printf 'retry_diagnosis=%s\n' "${RETRY_DIAGNOSIS//$'\n'/ }"
    printf 'retry_correction=%s\n' "${RETRY_CORRECTION//$'\n'/ }"
  fi
} > "$RESULT_ROOT/run-manifest.txt"

START_AT="${UI_SCREENSHOT_START_AT:-}"
HAS_STARTED=0
[[ -z "$START_AT" ]] && HAS_STARTED=1

while IFS='|' read -r TEST_NAME FIXTURE_ID FIXTURE_ACTOR; do
  [[ -z "$TEST_NAME" || "$TEST_NAME" == \#* ]] && continue
  if [[ "$HAS_STARTED" -eq 0 ]]; then
    [[ "$TEST_NAME" == "$START_AT" ]] || continue
    HAS_STARTED=1
  fi
  RESULT_PATH="$RESULT_ROOT/results/$TEST_NAME.xcresult"
  ATTACHMENT_PATH="$RESULT_ROOT/attachments/$TEST_NAME"
  TEST_LOG="$RESULT_ROOT/logs/$TEST_NAME.log"
  FAILURE_PATH="$RESULT_ROOT/failures/$TEST_NAME"

  # iOS runtimes do not include killall. A successful shutdown guarantees that
  # neither the extension nor its preferences daemon can retain the prior route.
  xcrun simctl shutdown "$DEVICE_ID"
  PREFERENCES_PATH="$EXTENSION_DEFAULTS_DOMAIN.plist"
  mkdir -p "$(dirname "$PREFERENCES_PATH")"
  if [[ ! -f "$PREFERENCES_PATH" ]]; then
    plutil -create xml1 "$PREFERENCES_PATH"
  fi
  # Edit the stopped simulator's plist directly, avoiding the host defaults cache.
  for KEY in uls.debug.launchFixtureID uls.debug.launchActorID; do
    if /usr/libexec/PlistBuddy -c "Print :$KEY" "$PREFERENCES_PATH" >/dev/null 2>&1; then
      /usr/libexec/PlistBuddy -c "Delete :$KEY" "$PREFERENCES_PATH"
    fi
  done
  # Production opt-in journeys start undecided; other catalogs retain a decided teaching baseline.
  if [[ "$TEST_NAME" == testTutorialOptInProduction* ]]; then
    for KEY in uls.tutorialPopupsEnabled uls.tutorialOptInHandled; do
      /usr/libexec/PlistBuddy -c "Delete :$KEY" "$PREFERENCES_PATH" >/dev/null 2>&1 || true
    done
  elif ! /usr/libexec/PlistBuddy -c 'Print :uls.tutorialPopupsEnabled' "$PREFERENCES_PATH" >/dev/null 2>&1; then
    /usr/libexec/PlistBuddy -c 'Add :uls.tutorialPopupsEnabled bool true' "$PREFERENCES_PATH"
  fi
  /usr/libexec/PlistBuddy -c 'Delete :uls.debug.setupHelpPreview' "$PREFERENCES_PATH" >/dev/null 2>&1 || true
  /usr/libexec/PlistBuddy -c 'Delete :uls.debug.bankHelpPreview' "$PREFERENCES_PATH" >/dev/null 2>&1 || true
  if [[ "$TEST_NAME" == testSetupHelpPreview || "$TEST_NAME" == testResourceHelpPreview || "$TEST_NAME" == testBankHelpPreview || "$TEST_NAME" == testSevenHelpPreview || "$TEST_NAME" == testBuildHelpPreview || "$TEST_NAME" == testTradeHelpPreview || "$TEST_NAME" == testScoreHelpPreview* ]]; then
    /usr/libexec/PlistBuddy -c 'Add :uls.debug.setupHelpPreview bool true' "$PREFERENCES_PATH"
  fi
  if [[ "$TEST_NAME" == testBankHelpPreview ]]; then
    /usr/libexec/PlistBuddy -c 'Add :uls.debug.bankHelpPreview bool true' "$PREFERENCES_PATH"
  fi
  /usr/libexec/PlistBuddy -c 'Delete :uls.debug.tipsOptInPreview' "$PREFERENCES_PATH" >/dev/null 2>&1 || true
  if [[ "$TEST_NAME" == testTutorialOptInPreview* ]]; then
    /usr/libexec/PlistBuddy -c 'Add :uls.debug.tipsOptInPreview bool true' "$PREFERENCES_PATH"
  fi
  /usr/libexec/PlistBuddy -c 'Delete :uls.debug.hostLayoutProbe' "$PREFERENCES_PATH" >/dev/null 2>&1 || true
  if [[ "${UI_SCREENSHOT_HOST_LAYOUT_PROBE:-0}" == "1" ]]; then
    /usr/libexec/PlistBuddy -c 'Add :uls.debug.hostLayoutProbe bool true' "$PREFERENCES_PATH"
  fi
  /usr/libexec/PlistBuddy -c 'Delete :uls.debug.devCardsPolishPreview' "$PREFERENCES_PATH" >/dev/null 2>&1 || true
  /usr/libexec/PlistBuddy -c 'Delete :uls.debug.referenceCopyPreview' "$PREFERENCES_PATH" >/dev/null 2>&1 || true
  /usr/libexec/PlistBuddy -c 'Delete :uls.debug.lobbyTabletopPreview' "$PREFERENCES_PATH" >/dev/null 2>&1 || true
  /usr/libexec/PlistBuddy -c 'Delete :uls.debug.utilityPaperPreview' "$PREFERENCES_PATH" >/dev/null 2>&1 || true
  if [[ "$TEST_NAME" == testTableReferenceCopyPreview ]]; then
    /usr/libexec/PlistBuddy -c 'Add :uls.debug.referenceCopyPreview bool true' "$PREFERENCES_PATH"
  fi
  /usr/libexec/PlistBuddy -c 'Delete :uls.debug.setupBuildChooser' "$PREFERENCES_PATH" >/dev/null 2>&1 || true
  /usr/libexec/PlistBuddy -c 'Delete :uls.debug.groupedBuildSupply' "$PREFERENCES_PATH" >/dev/null 2>&1 || true
  /usr/libexec/PlistBuddy -c 'Delete :uls.debug.buildBowl' "$PREFERENCES_PATH" >/dev/null 2>&1 || true
  /usr/libexec/PlistBuddy -c 'Delete :uls.debug.playerActionRow' "$PREFERENCES_PATH" >/dev/null 2>&1 || true
  /usr/libexec/PlistBuddy -c 'Delete :uls.debug.floatingRoster' "$PREFERENCES_PATH" >/dev/null 2>&1 || true
  /usr/libexec/PlistBuddy -c 'Delete :uls.debug.playerSeats' "$PREFERENCES_PATH" >/dev/null 2>&1 || true
  /usr/libexec/PlistBuddy -c 'Delete :uls.debug.sixPlayerRoster' "$PREFERENCES_PATH" >/dev/null 2>&1 || true
  /usr/libexec/PlistBuddy -c 'Delete :uls.debug.cornerPlayerTabs' "$PREFERENCES_PATH" >/dev/null 2>&1 || true
  /usr/libexec/PlistBuddy -c 'Delete :uls.debug.cornerSeatCount' "$PREFERENCES_PATH" >/dev/null 2>&1 || true
  /usr/libexec/PlistBuddy -c 'Delete :uls.debug.cornerScoreBadge' "$PREFERENCES_PATH" >/dev/null 2>&1 || true
  /usr/libexec/PlistBuddy -c 'Delete :uls.debug.cornerAvatarsOnly' "$PREFERENCES_PATH" >/dev/null 2>&1 || true
  # Approved-layout review uses the ordinary user preference, never design flags.
  if [[ "$TEST_NAME" == testApprovedTable* ]]; then
    /usr/libexec/PlistBuddy -c 'Delete :uls.tutorialPopupsEnabled' "$PREFERENCES_PATH" >/dev/null 2>&1 || true
    /usr/libexec/PlistBuddy -c 'Add :uls.tutorialPopupsEnabled bool false' "$PREFERENCES_PATH"
  fi
  if [[ "$TEST_NAME" == testWoodCornerTabs* ]]; then
    /usr/libexec/PlistBuddy -c 'Add :uls.debug.cornerPlayerTabs bool true' "$PREFERENCES_PATH"
    case "$TEST_NAME" in
      testWoodCornerTabsThreePlayers) CORNER_SEAT_COUNT=3 ;;
      testWoodCornerTabsFivePlayers) CORNER_SEAT_COUNT=5 ;;
      testWoodCornerTabsSixPlayers|testWoodCornerTabsPlayerDetails|testWoodCornerTabsLongUsernamesSix|testWoodCornerTabsScoreBadgeSix) CORNER_SEAT_COUNT=6 ;;
      *) CORNER_SEAT_COUNT=4 ;;
    esac
    /usr/libexec/PlistBuddy -c "Add :uls.debug.cornerSeatCount integer $CORNER_SEAT_COUNT" "$PREFERENCES_PATH"
  fi
  /usr/libexec/PlistBuddy -c 'Delete :uls.debug.playerDetails' "$PREFERENCES_PATH" >/dev/null 2>&1 || true
  if [[ "$TEST_NAME" == testWoodCornerTabs* || "$TEST_NAME" == testCollapsibleOpponentRosterPreview || "$TEST_NAME" == testCompactPersonalScorePreview || "$TEST_NAME" == testPlayerDetailsPreview || "$TEST_NAME" == testFiveOpponentDetailsPreview ]]; then
    /usr/libexec/PlistBuddy -c 'Add :uls.debug.playerDetails bool true' "$PREFERENCES_PATH"
  fi
  if [[ "$TEST_NAME" == testPlayerSeatsPreview || "$TEST_NAME" == testBottomRosterFourPlayersPreview || "$TEST_NAME" == testSixPlayerRosterCompactPreview || "$TEST_NAME" == testWoodCornerTabs* || "$TEST_NAME" == testCollapsibleOpponentRosterPreview || "$TEST_NAME" == testCompactPersonalScorePreview || "$TEST_NAME" == testPlayerDetailsPreview || "$TEST_NAME" == testFiveOpponentDetailsPreview ]]; then
    /usr/libexec/PlistBuddy -c 'Add :uls.debug.playerSeats bool true' "$PREFERENCES_PATH"
  fi
  if [[ "$TEST_NAME" == testFloatingRosterPreview || "$TEST_NAME" == testPlayerSeatsPreview || "$TEST_NAME" == testBottomRosterFourPlayersPreview || "$TEST_NAME" == testSixPlayerRosterCompactPreview || "$TEST_NAME" == testWoodCornerTabs* || "$TEST_NAME" == testCollapsibleOpponentRosterPreview || "$TEST_NAME" == testCompactPersonalScorePreview || "$TEST_NAME" == testPlayerDetailsPreview || "$TEST_NAME" == testFiveOpponentDetailsPreview ]]; then
    /usr/libexec/PlistBuddy -c 'Add :uls.debug.floatingRoster bool true' "$PREFERENCES_PATH"
  fi
  if [[ "$TEST_NAME" == testPlayerActionRowReferencePreview || "$TEST_NAME" == testFloatingRosterPreview || "$TEST_NAME" == testPlayerSeatsPreview || "$TEST_NAME" == testBottomRosterFourPlayersPreview || "$TEST_NAME" == testSixPlayerRosterCompactPreview || "$TEST_NAME" == testWoodCornerTabs* || "$TEST_NAME" == testCollapsibleOpponentRosterPreview || "$TEST_NAME" == testCompactPersonalScorePreview || "$TEST_NAME" == testPlayerDetailsPreview || "$TEST_NAME" == testFiveOpponentDetailsPreview ]]; then
    /usr/libexec/PlistBuddy -c 'Add :uls.debug.playerActionRow bool true' "$PREFERENCES_PATH"
  fi
  if [[ "$TEST_NAME" == testPersistentHandAvailableBuildPreview || "$TEST_NAME" == testPlayerActionRowReferencePreview || "$TEST_NAME" == testFloatingRosterPreview || "$TEST_NAME" == testPlayerSeatsPreview || "$TEST_NAME" == testBottomRosterFourPlayersPreview || "$TEST_NAME" == testSixPlayerRosterCompactPreview || "$TEST_NAME" == testWoodCornerTabs* || "$TEST_NAME" == testCollapsibleOpponentRosterPreview || "$TEST_NAME" == testCompactPersonalScorePreview || "$TEST_NAME" == testPlayerDetailsPreview || "$TEST_NAME" == testFiveOpponentDetailsPreview ]]; then
    /usr/libexec/PlistBuddy -c 'Add :uls.debug.buildBowl bool true' "$PREFERENCES_PATH"
    /usr/libexec/PlistBuddy -c 'Delete :uls.tutorialPopupsEnabled' "$PREFERENCES_PATH" >/dev/null 2>&1 || true
    /usr/libexec/PlistBuddy -c 'Add :uls.tutorialPopupsEnabled bool false' "$PREFERENCES_PATH"
  fi
  /usr/libexec/PlistBuddy -c 'Delete :uls.debug.playerToolMat' "$PREFERENCES_PATH" >/dev/null 2>&1 || true
  if [[ "$TEST_NAME" == testPlayerStripToolMatPreview ]]; then
    /usr/libexec/PlistBuddy -c 'Add :uls.debug.playerToolMat bool true' "$PREFERENCES_PATH"
    /usr/libexec/PlistBuddy -c 'Delete :uls.tutorialPopupsEnabled' "$PREFERENCES_PATH" >/dev/null 2>&1 || true
    /usr/libexec/PlistBuddy -c 'Add :uls.tutorialPopupsEnabled bool false' "$PREFERENCES_PATH"
  fi
  /usr/libexec/PlistBuddy -c 'Delete :uls.debug.sharedPropTray' "$PREFERENCES_PATH" >/dev/null 2>&1 || true
  if [[ "$TEST_NAME" == testSharedPropTrayPreview ]]; then
    /usr/libexec/PlistBuddy -c 'Add :uls.debug.sharedPropTray bool true' "$PREFERENCES_PATH"
    /usr/libexec/PlistBuddy -c 'Delete :uls.tutorialPopupsEnabled' "$PREFERENCES_PATH" >/dev/null 2>&1 || true
    /usr/libexec/PlistBuddy -c 'Add :uls.tutorialPopupsEnabled bool false' "$PREFERENCES_PATH"
  fi
  /usr/libexec/PlistBuddy -c 'Delete :uls.debug.gatheredSupply' "$PREFERENCES_PATH" >/dev/null 2>&1 || true
  if [[ "$TEST_NAME" == testGatheredBuildSupplyPreview ]]; then
    /usr/libexec/PlistBuddy -c 'Add :uls.debug.gatheredSupply bool true' "$PREFERENCES_PATH"
    /usr/libexec/PlistBuddy -c 'Delete :uls.skipAnimations' "$PREFERENCES_PATH" >/dev/null 2>&1 || true
    /usr/libexec/PlistBuddy -c 'Add :uls.skipAnimations bool false' "$PREFERENCES_PATH"
    /usr/libexec/PlistBuddy -c 'Delete :uls.tutorialPopupsEnabled' "$PREFERENCES_PATH" >/dev/null 2>&1 || true
    /usr/libexec/PlistBuddy -c 'Add :uls.tutorialPopupsEnabled bool false' "$PREFERENCES_PATH"
  fi
  /usr/libexec/PlistBuddy -c 'Delete :uls.debug.buildSupplyVariant' "$PREFERENCES_PATH" >/dev/null 2>&1 || true
  if [[ "$TEST_NAME" == testGroupedBuildSupplyPreview || "$TEST_NAME" == testBuildSupplyVariants* || "$TEST_NAME" == testBuildSupplyRackPreview ]]; then
    /usr/libexec/PlistBuddy -c 'Add :uls.debug.groupedBuildSupply bool true' "$PREFERENCES_PATH"
    /usr/libexec/PlistBuddy -c 'Delete :uls.tutorialPopupsEnabled' "$PREFERENCES_PATH" >/dev/null 2>&1 || true
    /usr/libexec/PlistBuddy -c 'Add :uls.tutorialPopupsEnabled bool false' "$PREFERENCES_PATH"
  fi
  if [[ "$TEST_NAME" == testBuildSupplyRackPreview ]]; then
    /usr/libexec/PlistBuddy -c 'Add :uls.debug.buildSupplyVariant integer 4' "$PREFERENCES_PATH"
  fi
  if [[ "$TEST_NAME" == testSetupBuildChooserPreview ]]; then
    /usr/libexec/PlistBuddy -c 'Add :uls.debug.setupBuildChooser bool true' "$PREFERENCES_PATH"
    /usr/libexec/PlistBuddy -c 'Delete :uls.tutorialPopupsEnabled' "$PREFERENCES_PATH" >/dev/null 2>&1 || true
    /usr/libexec/PlistBuddy -c 'Add :uls.tutorialPopupsEnabled bool false' "$PREFERENCES_PATH"
  fi
  /usr/libexec/PlistBuddy -c 'Delete :uls.debug.portraitReference' "$PREFERENCES_PATH" >/dev/null 2>&1 || true
  if [[ "$TEST_NAME" == testPortraitReferencePickup ]]; then
    /usr/libexec/PlistBuddy -c 'Add :uls.debug.portraitReference bool true' "$PREFERENCES_PATH"
    /usr/libexec/PlistBuddy -c 'Delete :uls.skipAnimations' "$PREFERENCES_PATH" >/dev/null 2>&1 || true
  fi
  /usr/libexec/PlistBuddy -c 'Delete :uls.debug.devDrawHelpPreview' "$PREFERENCES_PATH" >/dev/null 2>&1 || true
  if [[ "$TEST_NAME" == testDevDrawHelpPreview ]]; then
    /usr/libexec/PlistBuddy -c 'Add :uls.debug.devDrawHelpPreview bool true' "$PREFERENCES_PATH"
  fi
  # These teaching journeys need a fresh local preference baseline, not a fresh game rule state.
  if [[ "$TEST_NAME" == testSlidingBuildCostsReference* || "$TEST_NAME" == testAutomaticDevBankTeaching || "$TEST_NAME" == testTableReferenceCopyPreview || "$TEST_NAME" == testDevPurchaseTeachingCadence || "$TEST_NAME" == testDevDrawHelpPreview || "$TEST_NAME" == testGameplayActionBuyDevCardCommitsCanonicalState || "$TEST_NAME" == testTutorialTimingPreferenceControls || "$TEST_NAME" == testDevPolishBankAndOwnedCards ]]; then
    for KEY in uls.tutorialPopupsEnabled uls.disabledTutorialTips uls.devTeachingTurns uls.learnedDevCardKinds uls.devCardGeneralIntroSeen; do
      /usr/libexec/PlistBuddy -c "Delete :$KEY" "$PREFERENCES_PATH" >/dev/null 2>&1 || true
    done
    /usr/libexec/PlistBuddy -c 'Add :uls.tutorialPopupsEnabled bool true' "$PREFERENCES_PATH"
  fi
  if [[ "${FIXTURE_ID:-}" == preview-cost-* || "${FIXTURE_ID:-}" == preview-dev-timing-* ]]; then
    /usr/libexec/PlistBuddy -c 'Delete :uls.preview.tutorialPopupsEnabled' "$PREFERENCES_PATH" >/dev/null 2>&1 || true
    /usr/libexec/PlistBuddy -c 'Add :uls.preview.tutorialPopupsEnabled bool true' "$PREFERENCES_PATH"
  fi
  if [[ -n "${FIXTURE_ID:-}" ]]; then
    /usr/libexec/PlistBuddy -c "Add :uls.debug.launchFixtureID string $FIXTURE_ID" "$PREFERENCES_PATH"
    /usr/libexec/PlistBuddy -c "Add :uls.debug.launchActorID string ${FIXTURE_ACTOR:-host}" "$PREFERENCES_PATH"
    [[ "$(/usr/libexec/PlistBuddy -c 'Print :uls.debug.launchFixtureID' "$PREFERENCES_PATH")" == "$FIXTURE_ID" ]]
    [[ "$(/usr/libexec/PlistBuddy -c 'Print :uls.debug.launchActorID' "$PREFERENCES_PATH")" == "${FIXTURE_ACTOR:-host}" ]]
    printf 'fixture.%s=%s actor=%s\n' \
      "$TEST_NAME" "$FIXTURE_ID" "${FIXTURE_ACTOR:-host}" \
      >> "$RESULT_ROOT/run-manifest.txt"
  fi
  cp "$PREFERENCES_PATH" "$RESULT_ROOT/logs/$TEST_NAME.launch-preferences.plist"
  xcrun simctl boot "$DEVICE_ID"
  xcrun simctl bootstatus "$DEVICE_ID" -b
  printf 'running=%s\n' "$TEST_NAME" | tee -a "$RESULT_ROOT/run-manifest.txt"
  VIDEO_PID=""
  if [[ "${UI_SCREENSHOT_RECORD_VIDEO:-0}" == "1" ]]; then
    python3 -c 'import time; print(time.time())' > "$RESULT_ROOT/videos/$TEST_NAME.started-at"
    xcrun simctl io "$DEVICE_ID" recordVideo \
      --codec=h264 \
      "$RESULT_ROOT/videos/$TEST_NAME.mp4" \
      >/dev/null 2>&1 &
    VIDEO_PID="$!"
    sleep 1
  fi

  set +e
  xcodebuild \
    test-without-building \
    -xctestrun "$XCTESTRUN_PATH" \
    -destination "id=$DEVICE_ID" \
    -only-testing:"UnluckySevensUITests/MessagesExtensionDesignSliceUITests/$TEST_NAME" \
    -resultBundlePath "$RESULT_PATH" \
    -quiet \
    2>&1 | tee "$TEST_LOG"
  TEST_STATUS="${PIPESTATUS[0]}"
  set -e

  if [[ -n "$VIDEO_PID" ]]; then
    kill -INT "$VIDEO_PID" >/dev/null 2>&1 || true
    wait "$VIDEO_PID" >/dev/null 2>&1 || true
  fi

  if [[ "$TEST_STATUS" -ne 0 ]]; then
    mkdir -p "$FAILURE_PATH"
    xcrun xcresulttool export attachments \
      --path "$RESULT_PATH" \
      --output-path "$FAILURE_PATH/attachments" \
      >"$FAILURE_PATH/attachment-export.log" 2>&1 || true
    xcrun xcresulttool get test-results summary \
      --path "$RESULT_PATH" \
      >"$FAILURE_PATH/test-summary.json" 2>"$FAILURE_PATH/test-summary-error.log" || true
    xcrun xcresulttool get test-results tests \
      --path "$RESULT_PATH" \
      >"$FAILURE_PATH/test-details.json" 2>"$FAILURE_PATH/test-details-error.log" || true
    xcrun simctl io "$DEVICE_ID" screenshot "$FAILURE_PATH/simulator.png" >/dev/null 2>&1 || true
    {
      printf 'failed=%s\n' "$TEST_NAME"
      printf 'failure_attempt=%s\n' "$ATTEMPT_NUMBER"
      printf 'failure_diagnostics=%s\n' "$FAILURE_PATH"
    } >> "$RESULT_ROOT/run-manifest.txt"
    exit "$TEST_STATUS"
  fi

  mkdir -p "$ATTACHMENT_PATH"
  xcrun xcresulttool export attachments \
    --path "$RESULT_PATH" \
    --output-path "$ATTACHMENT_PATH"
  HOST_DIAGNOSTIC_FILE="$(
    jq -r \
      '.[].attachments[]? | select(.suggestedHumanReadableName | contains("Host Layout Diagnostics")) | .exportedFileName' \
      "$ATTACHMENT_PATH/manifest.json" |
      head -n 1
  )"
  if [[ -n "$HOST_DIAGNOSTIC_FILE" && -f "$ATTACHMENT_PATH/$HOST_DIAGNOSTIC_FILE" ]]; then
    HOST_DIAGNOSTIC_VALUE="$(tr '\n' ' ' < "$ATTACHMENT_PATH/$HOST_DIAGNOSTIC_FILE")"
    printf 'host_layout.%s=%s\n' "$TEST_NAME" "$HOST_DIAGNOSTIC_VALUE" \
      >> "$RESULT_ROOT/run-manifest.txt"
  fi
  xcrun simctl io "$DEVICE_ID" screenshot "$RESULT_ROOT/stills/$TEST_NAME.png"
  printf 'passed=%s\n' "$TEST_NAME" | tee -a "$RESULT_ROOT/run-manifest.txt"
done < "$CATALOG"

printf 'finished_at_utc=%s\n' "$(date -u +%Y%m%dT%H%M%SZ)" >> "$RESULT_ROOT/run-manifest.txt"
printf 'UI screenshot catalog passed: %s\n' "$RESULT_ROOT"
