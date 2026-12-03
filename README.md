# CampusBook — University Facility Booking System

A booking system for **BITS Pilani, Dubai Campus**: academic and meeting rooms, the sports
complex and event venues, booked by the hour against a BITS ID.

It runs two ways over the same register and the same rules:

* a **Java (Swing)** desktop app, and
* a **website on localhost** — a Java HTTP server with a **JavaScript** front end.

No third-party libraries, no build tool, no network beyond your own machine — a JDK is all
you need.

---

## 1. Run it

```powershell
.\build.ps1
```

```powershell
.\run.ps1
```

`build.ps1` compiles every file under `src` into `build`. `run.ps1` starts the desktop app
(and builds first if `build` is empty). Requires **JDK 17 or newer** on `PATH` — developed
and tested on Temurin 21.

For the website instead:

```powershell
.\serve.ps1
```

That serves **http://localhost:8080** and opens a browser at it. Both ways read and write
the same `data` folder, so a court booked in the browser is gone from the desktop grid as
soon as it refreshes, and the other way round.

Without PowerShell:

```
javac -d build $(find src -name "*.java")
java -cp build campusbook.Main          # desktop
java -cp build campusbook.web.WebServer # website
```

Run it from the project folder, so that `data`, `web` and `assets` are found.

Useful switches:

| Command | What it does |
| --- | --- |
| `.\run.ps1 -Fresh` | Deletes `data` and writes the sample data set again |
| `.\run.ps1 -Data C:\path\to\data` | Keeps the register somewhere else |
| `.\serve.ps1 -Port 9000` | Serves the website on another port |
| `.\serve.ps1 -Fresh` | The same reset, for the website |
| `.\serve.ps1 -NoBrowser` | Serves it without opening a browser window |
| `java -Dcampusbook.data=... -cp build campusbook.Main` | The desktop app by hand |
| `java -Dcampusbook.port=8080 -cp build campusbook.web.WebServer` | The website by hand |

---

## 2. Sign in

The first launch writes a sample register into `data` and prints the folder it used. The
login screen lists the demo accounts; clicking one fills the form.

| BITS ID | Password | Role | Who it is |
| --- | --- | --- | --- |
| `2025ACPS0450U` | `student123` | Student | Aarav Menon, B.E. Computer Science |
| `2025ACPS0127U` | `student123` | Student | Sara Haddad |
| `2024AAPS0188U` | `club123` | Club executive | Zara Khan, ACM Student Chapter |
| `2023APPS0311U` | `club123` | Club executive | Rohan Iyer, Music Club |
| `2024ABPS0076U` | `club123` | Club executive | Noor Al Mansoori, Sports Council |
| `FAC1042` | `faculty123` | Faculty / staff | Dr. Meera Nair |
| `FAC1108` | `faculty123` | Faculty / staff | Prof. Imran Sheikh |
| `ADMIN01` | `admin123` | Administrator | Facilities Office |

Students and club executives can also register themselves from the login screen. The ID
decides the role and is checked against the campus formats:

* student / club executive — `2025ACPS0450U` (`^(19|20)\d{2}[A-Z0-9]{4}\d{4}U$`)
* faculty / staff — `FAC1042`
* administrator — `ADMIN01`

Passwords are stored as a salted SHA-256 hash in `data/users.csv`, never in the clear.
These are demo credentials for a demo register; change them before the app is used for
anything real.

---

## 3. What you can book

Three categories, 33 spaces in the sample inventory:

* **Academic & meeting** — Main Auditorium, Mini Auditorium, Seminar Halls 1–3,
  Conference Room, Board Room, classrooms, library discussion rooms.
  For guest lectures, club sessions, meetings, project reviews.
* **Sports complex** — badminton, table tennis, squash, basketball, volleyball, the
  gymnasium, football turf, cricket nets, the multipurpose indoor hall.
  This is the rush-hour problem the app is for: pre-book the hour instead of queueing.
* **Event facilities** — Main Open Ground, Campus Plaza (food stall zone), Amphitheatre,
  Multipurpose Event Hall, Academic Block Atrium, Hostel Side Lawn.

### The booking rules the service enforces

| Rule | Detail |
| --- | --- |
| **One slot, one booking** | An hour already held by another ID cannot be booked again. The refusal names the booking that holds it. |
| Slot model | Hourly, half-open: 6 PM–7 PM and 7 PM–8 PM do not clash; 6 PM–8 PM and 7 PM–9 PM do. |
| Blocking statuses | `PENDING`, `CONFIRMED` and `COMPLETED` hold a slot. `CANCELLED` and `REJECTED` release it immediately. |
| Booking window | Up to **45 days** ahead; never in the past, and not an hour that has already started today. |
| Opening hours | Each facility has its own open and close hour and a maximum number of hours per booking. |
| Role access | Each facility lists the roles allowed to book it (the auditorium is staff and club executives only, for instance). An administrator may book anything. |
| Student sports cap | A student may hold **2 hours of sports facilities per day**. |
| Pending cap | **6** requests awaiting approval per account at a time. |
| Capacity | Attendee count must fit the seats on record. |
| Club executives | Must book against one of their clubs. |
| Confirmation | Sports and classroom slots confirm instantly. Halls, grounds and the auditorium go to the facilities office and sit as *Awaiting approval* — the slot is held for the requester meanwhile. |
| Booking ID | `CB-2026-00031`, issued on confirmation, shown on a receipt you can copy, and quoted at the facility desk. |
| Housekeeping | On startup, past bookings close out as `COMPLETED` and pending requests whose date has passed are marked rejected as lapsed. |

### Campus events

JASHAN, BSF, Tech Week and Orientation are modelled as **campus events** that hold their
venues for their dates. While an event holds a venue:

* students see those hours as *Held for an event*;
* club executives, faculty and the facilities office can still book them, and the booking
  is tagged with the event — that is how a club takes a stall pitch at the JASHAN plaza or
  a performance slot on the main ground.

Events are editable (Campus events → Add / Edit), including which venues they hold.

---

## 4. The four roles

| Role | Can do |
| --- | --- |
| **Student** | Book what their role allows, see their own bookings, cancel them, read the events list. |
| **Club executive** | Everything a student can, plus book on behalf of their club and against campus events; club bookings carry the club name. |
| **Faculty / staff** | Book academic and event spaces, and **approve or reject** requests. |
| **Administrator** | Everything: approvals, the whole register, reports, and the facility, club, event and user records. Administrator bookings confirm without approval. |

---

## 5. Screens

```
Dashboard      role-aware summary, quick actions, next up, approvals queue,
               what is free in the next hour, upcoming festivals
Book a facility  category → facility → date → hourly slot grid → details → receipt
My bookings    upcoming / awaiting approval / past / all, with cancel
Approvals      the queue, with a warning when two requests want the same slot
All bookings   the whole register, filterable, exportable as CSV
Reports        KPIs, what the numbers say, facility utilisation, HTML dashboard
Users          accounts, roles, password resets, deactivation
Facilities     the bookable inventory, opening hours, who may book each space
Campus events  festivals, the venues they hold, the slots booked inside them
Clubs          clubs and associations, their executives and their bookings
Account        your details, what your role may book, change password
```

`docs/screenshots` has a render of each screen, as the app draws it. The website carries
all of these except Users, which stays in the desktop app.

![Sign in](docs/screenshots/01-login.png)

![Booking a court](docs/screenshots/03-book-sports.png)

---

## 6. The website

`.\serve.ps1` serves CampusBook at **http://localhost:8080**. It is the same application:
the same `data` folder, the same `BookingService`, the same refusals word for word.

```
POST /api/login  /api/register  /api/logout
GET  /api/session  /api/bootstrap
GET  /api/slots?facility=SPC-BD-01&date=2026-12-11
GET  /api/bookings            POST /api/bookings
POST /api/bookings/cancel     POST /api/bookings/decide
GET  /api/bookings/pending    GET  /api/bookings/all
GET  /api/report              POST /api/password
```

* **Server** — `campusbook.web.WebServer`, built on the JDK's own
  `com.sun.net.httpserver`. It binds to `127.0.0.1` only, so nothing outside the machine
  can reach it. Sign-in issues a random session token in an `HttpOnly`, `SameSite=Strict`
  cookie; every mutation is taken under a lock on the register, so the desktop app and the
  browser cannot both take the same hour.
* **Front end** — `web/app/index.html`, `app.css`, `app.js`: plain JavaScript, no
  framework and no CDN. It mirrors the desktop screens — dashboard, booking grid, my
  bookings, approvals, the whole register, reports, facilities, events, clubs, account —
  and carries the same crest, type and palette. It reflows for a narrow window, so the
  booking grid works on a phone on campus Wi-Fi.
* **The rules are not in the browser.** The page greys out an hour someone else holds, but
  the refusal that matters comes from Java: *"Badminton Court 1 is already booked from
  2:00 PM to 3:00 PM on 2026-12-11 by another ID under booking CB-2026-00025."*

![The website](docs/screenshots/web-01-dashboard.jpg)

![Booking a court in the browser](docs/screenshots/web-02-book.jpg)

---

## 7. The JavaScript dashboard

**Reports → Open dashboard in browser** writes `reports/campusbook-dashboard.html` (next
to the data folder) and opens it. The Java side serialises the summary to JSON and injects
it into `web/dashboard.template.html` at the `/*__CAMPUSBOOK_DATA__*/` token; the page
itself is plain JavaScript that builds its SVG charts in the browser — bookings by
category, by status and by role, an hour-of-day profile, a day-by-day bar chart and a
sortable, filterable utilisation table. No CDN, no network access: the file opens on its
own, and can be mailed or printed.

---

## 8. Where things live

```
src/campusbook/
  Main.java                 entry point
  model/                    Role, FacilityCategory, Facility, Booking, BookingStatus,
                            CampusEvent, Club, User, Slots
  store/                    Csv, Database (CSV persistence), SeedData
  service/                  AuthService, BookingService (the rules), Passwords,
                            ReportService, Json
  ui/                       Theme, BitsLogo, UiKit, DatePicker, LoginFrame, MainFrame
  ui/panels/                one class per screen, plus dialogs
  web/WebServer.java        the localhost site: routes, sessions, JSON
web/app/                    the website - index.html, app.css, app.js
web/dashboard.template.html the HTML + JavaScript report
assets/logo.png             the crest the app and the site draw
data/                       the register, written on first launch
reports/                    generated dashboards
```

### Data files

`data` holds five CSV files — `users.csv`, `facilities.csv`, `clubs.csv`, `events.csv`,
`bookings.csv` — each with a `#` header line. They are written on every change and are
plain text, so the register can be read, diffed or edited outside the app. Delete the
folder (or run `.\run.ps1 -Fresh`) to start again from the sample data.

---

## 9. Branding

The header, the sign-in screen and the website all draw the institute crest from
`assets/logo.png` — the real artwork, with its background flooded to transparency so it
sits on navy as cleanly as on white. `assets/logo-source.png` keeps the untouched original.
Replace `logo.png` and both the desktop app and the site follow; if the file is missing,
`BitsLogo` falls back to a navy-and-gold mark drawn in code.

The rest is one type scale and one palette, defined once in `campusbook.ui.Theme` and
mirrored as CSS custom properties at the top of `web/app/app.css` — navy `#0B2B4F`, page
`#F7F8FA`, a 12px radius, Segoe UI Semilight for display text and Semibold for emphasis.

---

## 10. A note on the sample data

The facility inventory, club list and festival dates that ship in `SeedData` are **sample
data, not an authoritative record of the campus**. They are there so the app has something
to show on first launch. Correct them from the Facilities, Clubs and Campus events screens
(or edit the CSV files) before using the app for real bookings — in particular the
festival dates, which are seeded relative to the day you first run it.
