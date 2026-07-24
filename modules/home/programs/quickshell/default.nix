{ inputs, pkgs, ... }:
{
	imports = [
		inputs.caelestia-shell.homeManagerModules.default
	];

	programs.caelestia = {
		enable = true;

		systemd = {
			enable = true;
			target = "graphical-session.target";
			environment = [];
		};

		cli = {
			enable = true;

			settings.theme.enableGtk = true;
		};

		settings = {
			appearance = {
				anim = {
					durations = {
						scale = 1;
					};
				};

				font = {
					size = {
						scale = 1;
					};
				};

				padding.scale = 1;
				rounding.scale = 1;
				spacing.scale = 1;

				transparency = {
					enabled = true;
					base = 0.85;
					layers = 0.8;
				};
			};
		};
	};
}
