# Pet Hunters donations

Installed in Studio Edit. The original UIverse Top Donators model is archived under ServerStorage.DonorOriginal. The installer expects this archive and an unmodified plaza display. Do not rerun on the installed place. The previous display faces and the original demo server enabled state are in ServerStorage.BeforeDonations_1797241015.

ReplicatedStorage.UIverseDonate.Config maps nine developer products. The donation menu requests local prices. The leaderboard counts CurrencySpent. Product choice selects the effect, with Tiny Tip and Small Tip sharing the kit's lowest tier. The UI pack demo server was disabled to avoid competing ProcessReceipt callbacks. Future products must share the single handler in DonationBoardServer.

In Studio, the board uses session memory. Live servers use PH_DonorLedger_v1 and PH_DonorTotals_v1. Keep the ledger and index together. CheckReceipts deliberately simulates write failures with mock data. CheckProducts uses fake prompts. CheckUI renders temporary board copies.

In Studio Play, Top Donators defaults to free previews at base amounts. These use the session leaderboard and reset on stop. Click the footer to switch to Roblox purchase prompts with local prices. Studio receipts with missing or zero spend use the configured amount. Live servers only use verified receipts with positive spend. Preview requests have a two-second cooldown.

Try Mythic first, then check Tiny Tip and both board faces. Check camera restoration and audio permissions. Filter Output by [Donations] to follow Preview, Receipt, Dispatch and Client FX. CheckWorldFX and CheckClientFX run on isolated copies with simulated timing in Edit mode. Verify live persistence separately after publishing.

The previous four scripts are backed up in ServerStorage.BeforeDonationPreview_1797241598.
