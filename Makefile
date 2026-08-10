.PHONY: bootstrap test analyze format format-check

bootstrap:
	cd mobile/open_setup_app && flutter create --platforms=android,ios --org dev.opensetup --project-name open_setup_app . && flutter pub get

test:
	cd mobile/open_setup_app && flutter test

analyze:
	cd mobile/open_setup_app && flutter analyze --no-fatal-infos

format:
	cd mobile/open_setup_app && dart format lib test

format-check:
	cd mobile/open_setup_app && dart format --set-exit-if-changed lib test
