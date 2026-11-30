--!strict
local StoreConfigs = {}

StoreConfigs.Passes = {
	{Id = 'DoubleCash', PassId = 2099336411, Name = '2X CASH', Text = 'DOUBLE DIRHAMS FROM EVERY SALE AND EVERY RENT DAY. FOREVER!', Icon = 'Cash', Color = 'Leaf'},
	{Id = 'VIP', PassId = 2099312493, Name = 'VIP BUILDER', Text = 'GOLD VIP TAG, VIP FURNITURE AND +10% ON EVERY SALE', Icon = 'Star', Color = 'Sun'},
	{Id = 'Royal', PassId = 2102023670, Name = 'ROYAL COLLECTION', Text = 'UNLOCKS 10 ROYAL FURNITURE PIECES IN THE SHOP', Icon = 'Sofa', Color = 'Violet'},
	{Id = 'FastRent', PassId = 2100302522, Name = 'FAST RENT', Text = 'YOUR TENANTS PAY RENT TWICE AS OFTEN', Icon = 'Key', Color = 'Sky'},
	{Id = 'BigGift', PassId = 2098568571, Name = 'BIG GIFTS', Text = 'YOUR FREE GIFT IS WORTH 3X MORE', Icon = 'Gift', Color = 'Berry'}
}

StoreConfigs.Products = {
	{Id = 'Starter', ProductId = 3737809760, Tab = 'Packs', Name = 'STARTER PACK', Text = '10,000 DIRHAMS + THE BUILDER GNOME', Icon = 'Gift', Color = 'Berry', Dirhams = 10000, Prize = 'BuilderGnome', Once = true},
	{Id = 'CashS', ProductId = 3737809877, Tab = 'Cash', Name = 'POCKET MONEY', Text = '+2,500 DIRHAMS', Icon = 'Coin', Color = 'Leaf', Dirhams = 2500},
	{Id = 'CashM', ProductId = 3737809948, Tab = 'Cash', Name = 'BAG OF CASH', Text = '+12,000 DIRHAMS', Icon = 'Cash', Color = 'Leaf', Dirhams = 12000},
	{Id = 'CashL', ProductId = 3737810027, Tab = 'Cash', Name = 'CASH CRATE', Text = '+40,000 DIRHAMS', Icon = 'Cash', Color = 'Teal', Dirhams = 40000},
	{Id = 'CashXL', ProductId = 3737810116, Tab = 'Cash', Name = 'BUILDER BANK', Text = '+150,000 DIRHAMS', Icon = 'Trophy', Color = 'Sun', Dirhams = 150000},
	{Id = 'Boost', ProductId = 3737810493, Tab = 'Packs', Name = '2X CASH BOOST', Text = 'DOUBLE DIRHAMS FOR 30 MINUTES', Icon = 'Sparkle', Color = 'Coral', Minutes = 30},
	{Id = 'RentNow', ProductId = 3737810606, Tab = 'Packs', Name = 'RENT DAY NOW', Text = 'COLLECT 3 RENT DAYS FROM ALL TENANTS RIGHT NOW', Icon = 'Key', Color = 'Sky', RentDays = 3},
	{Id = 'NewClients', ProductId = 3737810682, Tab = 'Packs', Name = 'NEW CLIENTS', Text = 'FRESH OFFERS ON ALL YOUR JOB BOARDS', Icon = 'Clipboard', Color = 'Violet', NewClients = true}
}

StoreConfigs.Tabs = {
	{Id = 'Passes', Name = 'PASSES'},
	{Id = 'Cash', Name = 'DIRHAMS'},
	{Id = 'Packs', Name = 'BOOSTS'}
}

StoreConfigs.VipSellBonus = 0.1
StoreConfigs.PremiumBonus = 0.1
StoreConfigs.BigGift = 3
StoreConfigs.StarterOffer = 90
-- the starter pack popup shows at most once per this many seconds (one day)
StoreConfigs.StarterOfferGap = 24 * 60 * 60

return StoreConfigs
