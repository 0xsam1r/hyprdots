-- Accept GTK CSS (Waybar) without noisy errors
return {
	settings = {
		css = {
			validate = false,
			lint = {
				emptyRules = "ignore",
				unknownProperties = "ignore",
				unknownAtRules = "ignore",
				unknownVendorSpecificProperties = "ignore",
				vendorPrefix = "ignore",
				duplicateProperties = "ignore",
			},
		},
		scss = { lint = { emptyRules = "ignore", unknownAtRules = "ignore" } },
	},
}
