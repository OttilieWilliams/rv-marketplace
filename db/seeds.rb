alice = User.find_or_create_by(email: "alice@example.com") { |u| u.name = "Alice Nguyen" }
bob   = User.find_or_create_by(email: "bob@example.com")   { |u| u.name = "Bob Okafor" }
cara  = User.find_or_create_by(email: "cara@example.com")  { |u| u.name = "Cara Schmidt" }
dan   = User.find_or_create_by(email: "dan@example.com")   { |u| u.name = "Dan Reyes" }

listing1 = RVListing.find_or_create_by(title: "Classic Airstream, Byron Bay") do |l|
  l.description = "A beautifully restored 1970s Airstream trailer parked steps from the beach. Perfect for couples."
  l.location = "Byron Bay, NSW"
  l.price_per_day = 195.00
  l.owner = alice
end

listing2 = RVListing.find_or_create_by(title: "Family Motorhome, Great Ocean Road") do |l|
  l.description = "Spacious 6-berth motorhome with everything you need for a family road trip along the coast."
  l.location = "Torquay, VIC"
  l.price_per_day = 280.00
  l.owner = alice
end

listing3 = RVListing.find_or_create_by(title: "Off-Grid Camper Van, Blue Mountains") do |l|
  l.description = "Solar-powered camper van with rooftop tent. Built for adventurers who want to get off the beaten track."
  l.location = "Katoomba, NSW"
  l.price_per_day = 145.00
  l.owner = alice
end

listing4 = RVListing.find_or_create_by(title: "Luxury 5th Wheeler, Whitsundays") do |l|
  l.description = "Premium fifth-wheel caravan with full kitchen, king bed, and satellite TV. Park-side luxury."
  l.location = "Airlie Beach, QLD"
  l.price_per_day = 350.00
  l.owner = bob
end

listing5 = RVListing.find_or_create_by(title: "Retro Campervan, Margaret River") do |l|
  l.description = "Charming VW-style campervan decked out in vintage style. Hop between wineries in comfort."
  l.location = "Margaret River, WA"
  l.price_per_day = 120.00
  l.owner = bob
end

listing6 = RVListing.find_or_create_by(title: "Rugged 4WD Caravan, Kimberley") do |l|
  l.description = "Built tough for remote outback travel. Fully off-grid with water tanks and dual-battery setup."
  l.location = "Kununurra, WA"
  l.price_per_day = 225.00
  l.owner = bob
end

listing7 = RVListing.find_or_create_by(title: "Compact Pop-Top, Barossa Valley") do |l|
  l.description = "Easy to tow, easy to set up. A lightweight pop-top caravan ideal for weekend getaways."
  l.location = "Tanunda, SA"
  l.price_per_day = 95.00
  l.owner = bob
end

# Pending booking — cara hiring from alice
Booking.find_or_create_by(hirer: cara, rv_listing: listing1, start_date: "2026-05-10") do |b|
  b.end_date = "2026-05-15"
  b.status = "pending"
end

# Confirmed booking — dan hiring from bob
Booking.find_or_create_by(hirer: dan, rv_listing: listing4, start_date: "2026-06-01") do |b|
  b.end_date = "2026-06-07"
  b.status = "confirmed"
end

# Rejected booking — cara hiring from bob
Booking.find_or_create_by(hirer: cara, rv_listing: listing5, start_date: "2026-05-20") do |b|
  b.end_date = "2026-05-23"
  b.status = "rejected"
end

# Messages on listing1 — thread between alice (owner) and cara (hirer)
Message.find_or_create_by(user: cara, rv_listing: listing1, content: "Hi Alice! Is the Airstream available over Easter weekend?")
Message.find_or_create_by(user: alice, rv_listing: listing1, content: "Hi Cara! Yes it is — the dates look free. Feel free to put in a booking request.")
Message.find_or_create_by(user: cara, rv_listing: listing1, content: "Wonderful, just submitted one. Really looking forward to it!")
