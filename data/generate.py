#!/usr/bin/env python3
"""Write the course's source tables to data/*.csv. Standard library only, fixed seed.

The CSV files are committed and are the source of truth: every number in SPEC.md and
in the lessons comes from them. Run this only to change the dataset on purpose.
"""
import csv
import random
from datetime import date, datetime, timedelta
from pathlib import Path

OUT = Path(__file__).parent
R = random.Random(20200104)
TODAY = date(2020, 6, 30)  # the day the app database was copied
START = date(2019, 11, 1)


def pick(seq):
    return seq[int(R.random() * len(seq))]


def between(lo, hi):
    return lo + int(R.random() * (hi - lo + 1))


def at(day, lo=7, hi=22):
    return datetime(day.year, day.month, day.day, between(lo, hi), between(0, 59))


def write(name, header, rows):
    with open(OUT / f"{name}.csv", "w", newline="") as f:
        w = csv.writer(f, lineterminator="\n")
        w.writerow(header)
        w.writerows(rows)
    print(f"{name}: {len(rows)}")


countries = [("VN", "Vietnam"), ("SG", "Singapore"), ("KR", "South Korea"), ("AU", "Australia"), ("FR", "France")]
cities = [(1, "Hanoi", "North", "VN"), (2, "Da Nang", "Central", "VN"), (3, "Hoi An", "Central", "VN"),
          (4, "Ho Chi Minh City", "South", "VN"), (5, "Da Lat", "Central", "VN"), (6, "Singapore", "Singapore", "SG")]
hosts = [(i + 1, n, START - timedelta(days=60 - 4 * i)) for i, n in enumerate(
    ["Lan Pham", "Minh Vu", "Thu Dang", "Quang Bui", "Mai Do", "Son Ngo", "Grace Tan", "Hieu Ly", "Nga Ho", "Duc Mai"])]
amenities = [(1, "wifi"), (2, "kitchen"), (3, "pool"), (4, "parking"), (5, "washer"), (6, "air conditioning")]

FIRST = {"VN": ["Trang", "Khoa", "Yen", "Phuc", "Vy", "Long", "Ha", "Tam"], "SG": ["Wei", "Jia", "Marcus", "Siti"],
         "KR": ["Minjun", "Seoyeon", "Jiho"], "AU": ["Olivia", "Jack", "Ruby"], "FR": ["Camille", "Hugo", "Lea"]}
LAST = {"VN": ["Nguyen", "Tran", "Le", "Hoang", "Phan"], "SG": ["Lim", "Koh", "Ong"], "KR": ["Kim", "Park"],
        "AU": ["Smith", "Walker"], "FR": ["Martin", "Petit"]}
users = []
for i in range(1, 81):
    cc = pick(["VN"] * 5 + ["SG", "SG", "KR", "AU", "FR"])
    name = f"{pick(FIRST[cc])} {pick(LAST[cc])}"
    users.append([i, name, f"user{i}@example.com", cc, at(START - timedelta(days=30) + timedelta(days=int(i * 2.6)))])

ROOMS = ["entire home", "private room", "shared room"]
TITLES = ["Old Quarter Loft", "Lake View Studio", "Garden House", "Quiet Attic", "Riverside Room", "Cozy Studio",
          "Bamboo Villa", "Train Street Flat", "Beach Cabin", "Lantern House", "Pine Hill Lodge", "Cozy Studio",
          "Market Corner", "Sunrise Suite", "Rooftop Nest", "Rice Field Stay", "Marina Flat", "Tiny Courtyard",
          "Balcony Room", "Flower Valley Home", "Canal House", "Merlion Loft", "Hidden Alley", "Blue Door"]
CITY = [1, 1, 5, 1, 3, 1, 3, 1, 2, 3, 5, 4, 4, 2, 4, 3, 6, 1, 4, 5, 4, 6, 1, 2]
versions = {}  # listing_id -> [(changed_on, room_type, nightly_price_vnd), ...]
CHANGES = {2: ["2020-02-10"], 3: ["2020-01-20", "2020-04-15"], 5: ["2020-03-01"], 7: ["2020-05-04"], 8: ["2020-02-01", "2020-05-20"],
           10: ["2020-03-15"], 11: ["2020-04-01"], 12: ["2020-02-20"], 14: ["2020-01-15", "2020-03-20", "2020-06-01"],
           17: ["2020-04-10"], 19: ["2020-05-11"], 21: ["2020-06-15"]}
ROOM_FLIP = {(3, 1), (5, 0), (8, 0), (12, 0), (14, 1), (19, 0)}  # these changes also change the room type
listings = []
for i in range(1, 25):
    created = START - timedelta(days=between(1, 25))
    room, price = pick(ROOMS[:2] + [ROOMS[0], ROOMS[2]]), between(8, 36) * 50000
    vs = [(created, room, price)]
    for n, d in enumerate(CHANGES.get(i, [])):
        if (i, n) in ROOM_FLIP:
            room = "entire home" if room != "entire home" else "private room"
        price += pick([-2, 2, 3, 4]) * 50000
        vs.append((date.fromisoformat(d), room, price))
    versions[i] = vs
    listings.append([i, TITLES[i - 1], CITY[i - 1], room, price, created])
changes = sorted((d, i, room, price) for i, vs in versions.items() for d, room, price in vs)
changes = [(n + 1, i, d, room, price) for n, (d, i, room, price) in enumerate(changes)]

SPLITS = {4: [(2, 60), (5, 40)], 9: [(4, 50), (8, 50)], 14: [(4, 50), (9, 30), (10, 20)], 17: [(7, 70), (1, 30)], 20: [(3, 50), (6, 50)]}
listing_hosts = [(i, h, s) for i in range(1, 25) for h, s in SPLITS.get(i, [((i - 1) % 10 + 1, 100)])]
listing_amenities = []
for i in range(1, 25):
    has = [a for a in range(1, 7) if R.random() < [0.9, 0.5, 0.2, 0.35, 0.45, 0.7][a - 1]]
    listing_amenities += [(i, a) for a in (has if i != 18 else [])]  # listing 18 has none


def as_of(listing_id, day):
    return [v for v in versions[listing_id] if v[0] <= day][-1]


# --- bookings: 42 before 2020-01-04, then two known rows, then growth to 400 ---
early = sorted(at(START + timedelta(days=between(0, 63))) for _ in range(42))
known = [datetime(2020, 1, 4, 9, 12), datetime(2020, 1, 4, 10, 30)]
span = (TODAY - date(2020, 1, 5)).days
late = [at(date(2020, 1, 5) + timedelta(days=int(span * R.random() ** 0.85))) for _ in range(341)]
forced = [(i, d) for i, ds in CHANGES.items() for d in ds][:15]  # a booking on the very day a listing changed
slots = [(t, None) for t in early] + [(known[0], "43"), (known[1], "44")] + sorted(
    [(t, None) for t in late] + [(at(date.fromisoformat(d)), i) for i, d in forced], key=lambda s: s[0])
taken = {i: set() for i in range(1, 25)}
bookings, payments, events, reviews = [], [], [], []


def closed(listing_id, day):
    """Two gaps on purpose: Singapore (17, 22) has no bookings in June but still a ticket, and
    listing 21 has none after its last change, so its current version has no facts."""
    return (listing_id in (17, 22) and day >= date(2020, 6, 1)) or (listing_id == 21 and day >= date(2020, 6, 15))


def free_stay(listing_id, day):
    if closed(listing_id, day):
        return None
    for _ in range(200):
        check_in = day + timedelta(days=between(1, 40))
        nights = pick([1, 1, 2, 2, 2, 3, 3, 4, 5, 6])
        days = {check_in + timedelta(days=n) for n in range(nights)}
        if not days & taken[listing_id]:
            return check_in, nights, days
    return None


for n, (created, tag) in enumerate(slots, 1):
    day = created.date()
    user = pick([u for u in users if u[4].date() <= day])[0]
    listing = pick([i for i in range(1, 23) for _ in range(1 + i % 3)])  # 23 and 24 are never booked
    if tag == "43":
        user, listing = 12, 8
    elif tag == "44":
        user, listing = 5, 2
    elif tag:
        listing = tag
    stay = free_stay(listing, day)
    while stay is None:
        listing = pick(range(1, 23))
        stay = free_stay(listing, day)
    check_in, nights, days = stay
    check_out = check_in + timedelta(days=nights)
    if n not in (43, 44):
        if R.random() < 0.02:
            user = ""  # booked by phone, no account
        elif R.random() < 0.03:
            user = pick([81, 82, 83])  # account deleted later: no row in users
    _, _, price = as_of(listing, day)
    amount = nights * price
    cancelled = n not in (43, 44) and R.random() < 0.14
    if cancelled:
        state = "cancelled"
    elif check_out <= TODAY:
        state = "checked_out"
    elif check_in <= TODAY:
        state = "checked_in"
    elif (TODAY - day).days <= 12 and R.random() < 0.6:
        state = "pending"
    else:
        state = "confirmed"
    if not cancelled:
        taken[listing] |= days
    adults = pick([1, 2, 2, 2, 3])
    bookings.append([n, user, listing, created, check_in, nights, adults, pick([0, 0, 0, 1, 2]), pick([0, 0, 0, 0, 1]),
                     pick(["ios", "ios", "android", "web"]), state, amount])
    ev = [("booked", created)]
    confirmed = min(created + timedelta(hours=between(1, 40)), datetime(2020, 6, 30, 23, 0))
    deposit = amount * 3 // 10
    if state == "pending":
        if R.random() < 0.4:
            payments.append([n, created + timedelta(minutes=5), deposit, "deposit"])
    elif cancelled:
        when = min(created + timedelta(hours=between(3, 20)), datetime(2020, 6, 30, 23, 30))
        if R.random() < 0.5:
            payments.append([n, created + timedelta(minutes=5), deposit, "deposit"])
            payments.append([n, when, -deposit, "refund"])
        ev.append(("cancelled", when))
    else:
        if R.random() < 0.45:
            payments.append([n, created + timedelta(minutes=5), deposit, "deposit"])
            payments.append([n, confirmed, amount - deposit, "balance"])
        else:
            payments.append([n, confirmed, amount, "full"])
        ev.append(("confirmed", confirmed))
        if n % 40 == 7:  # the app retried: the same milestone twice
            ev.append(("confirmed", min(confirmed + timedelta(hours=30), datetime(2020, 6, 30, 23, 45))))
        if state in ("checked_in", "checked_out"):
            ev.append(("checked_in", at(check_in, 14, 20)))
        if state == "checked_out":
            ev.append(("checked_out", at(check_out, 8, 11)))
            wrote = check_out + timedelta(days=between(0, 5))
            if R.random() < 0.6 and wrote <= TODAY:
                reviews.append([n, pick([3, 4, 4, 5, 5, 5, 2]), at(wrote, 12, 22)])
    events += [(t, n, e) for e, t in ev]

payments = [(i + 1, *p) for i, p in enumerate(sorted(payments, key=lambda p: (p[1], p[0])))]
events = [(i + 1, b, e, t) for i, (t, b, e) in enumerate(sorted(events))]
reviews = [(i + 1, *r) for i, r in enumerate(sorted(reviews, key=lambda r: (r[2], r[0])))]
tickets = []
stayed = [b for b in bookings if b[1] != "" and b[1] <= 80]
for _ in range(69):
    b = pick(stayed)
    tickets.append((min(b[3] + timedelta(hours=between(1, 200)), datetime(2020, 6, 30, 21, 0)), b[1], b[2],
                    pick(["refund", "check-in", "noise", "cleaning", "price"])))
last_sg = [b for b in stayed if b[2] in (17, 22)][-1]
tickets.append((datetime(2020, 6, 9, 14, 5), last_sg[1], last_sg[2], "refund"))
tickets = [[i + 1, u, l, t, topic] for i, (t, u, l, topic) in enumerate(sorted(tickets))]
# planted, without using a random number: no user on ticket 20, a deleted user on ticket 50
tickets[19][1], tickets[49][1] = "", 81

# the export taken one day later: 3 listings changed, 1 is new, 1 (id 24) is gone, 20 did not change
next_day = [list(r) for r in listings]
next_day[2][4] += 100000
next_day[8][3] = "entire home" if next_day[8][3] != "entire home" else "private room"
next_day[14][3], next_day[14][4] = "private room" if next_day[14][3] == "entire home" else "entire home", next_day[14][4] - 50000
del next_day[23]  # so that rebuilding a dimension from the export loses a row
next_day.append([25, "Lotus Pond House", 3, "entire home", 900000, date(2020, 7, 1)])

L = ["id", "title", "city_id", "room_type", "nightly_price_vnd", "created_on"]
write("countries", ["country_code", "country_name"], countries)
write("cities", ["id", "city_name", "region", "country_code"], cities)
write("hosts", ["id", "host_name", "joined_on"], hosts)
write("users", ["id", "full_name", "email", "country_code", "signed_up_at"], users)
write("listings", L, listings)
write("listings_20200701", L, next_day)
write("listing_changes", ["id", "listing_id", "changed_on", "room_type", "nightly_price_vnd"], changes)
write("listing_hosts", ["listing_id", "host_id", "share_pct"], listing_hosts)
write("amenities", ["id", "amenity_name"], amenities)
write("listing_amenities", ["listing_id", "amenity_id"], listing_amenities)
write("bookings", ["id", "user_id", "listing_id", "created_at", "check_in", "nights", "adults", "children", "babies",
                   "platform", "state", "amount_vnd"], bookings)
write("payments", ["id", "booking_id", "paid_at", "amount_vnd", "kind"], payments)
write("booking_events", ["id", "booking_id", "event", "happened_at"], events)
write("reviews", ["id", "booking_id", "rating", "created_at"], reviews)
write("tickets", ["id", "user_id", "listing_id", "opened_at", "topic"], tickets)
