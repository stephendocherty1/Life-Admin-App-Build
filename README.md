# Life Admin Tracker

**A native iPhone app for staying on top of life admin: renewals, bills, deadlines and documents, all in one place.**

Built with SwiftUI and SwiftData. No account, no cloud and no subscription: everything stays on your phone.

## The problem

Life admin is scattered. Car insurance renews in one email, the boiler service is on a fridge magnet, the mortgage deal end date is in a PDF somewhere. Missing one costs money, usually by rolling onto a worse deal. This app puts it all in one list, with reminders before things are due.

## Features

- **Categories out of the box:** House, Bills, Car, Mortgage and Legal, plus your own (pick a name, icon and colour).
- **Overview screen:** what's overdue, what's due in the next 30 days, and what your recurring costs add up to per month.
- **Repeating items:** weekly, monthly, quarterly or yearly. Ticking one off rolls it to the next due date automatically.
- **Reminders:** a notification at 9am, three days before each due date (or on the day if it's closer than that).
- **Costs:** add an amount to any item. Recurring amounts are converted to a monthly total.
- **Reorder, edit and delete** categories and items with standard iOS gestures.

## How it's built

```mermaid
flowchart LR
    A[SwiftUI views] -->|@Query| B[(SwiftData store<br/>on device)]
    A -->|save / complete| C[AdminItem<br/>AdminCategory]
    C --> B
    C --> D[ReminderScheduler<br/>local notifications]
```

| Folder | What's in it |
|---|---|
| `LifeAdmin/Models` | `AdminCategory`, `AdminItem`, `Recurrence` and first-run seed data |
| `LifeAdmin/Views` | Overview, categories, category detail, item and category editors |
| `LifeAdmin/Services` | `ReminderScheduler`, which schedules local notifications |
| `LifeAdmin/Utilities` | Colour helpers and the icon and colour palette |

**Design choices**
- **SwiftData** for storage: native, fast and private, with no backend to run.
- **Repeating items roll forward** rather than creating new copies, so the list stays short.
- **Local notifications only:** reminders work offline and nothing leaves the phone.

## Running it

Requires a Mac with Xcode 15 or later. The app targets iOS 17 or later.

1. In Xcode, choose **File > New > Project > iOS App**. Name it `LifeAdmin`, with Interface **SwiftUI** and Storage **None**.
2. Delete the `ContentView.swift` and `LifeAdminApp.swift` files Xcode created.
3. Drag the `Models`, `Views`, `Services` and `Utilities` folders and `LifeAdminApp.swift` from this repo into the project. Tick **Copy items if needed**.
4. Choose an iPhone simulator, or your own iPhone, and press **Run**.

## Roadmap

- [ ] Attach documents and photos to items (policies, receipts, MOT certificates)
- [ ] Home screen widget showing the next three things due
- [ ] iCloud sync between iPhone and iPad
- [ ] Search across all items
- [ ] AI import: paste a renewal email and the item fills itself in

## Licence

MIT. See [LICENSE](LICENSE).
