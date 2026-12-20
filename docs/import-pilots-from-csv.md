# Import pilots from a CSV file

The contest app can add pilots from a CSV file to your participants list. The
file is read in the app and you review what was found before anything is saved.
Only pilots are imported, not contests, draws or scores. To import from
GliderScore instead, see [import pilots from GliderScore](import-pilots-from-gliderscore.md).

Start from the [template](pilots-template.csv).

## The file

- Plain text in UTF-8, one pilot per row, with a header row first. A byte order
  mark (added by some spreadsheet programs) is accepted.
- Columns are separated by commas. Semicolons and tabs also work, so a file
  saved by a spreadsheet in another locale opens as it is.
- Header names ignore case, and spaces or hyphens count as underscores
  (`First Name` is `first_name`). Columns can be in any order. Columns this
  import does not use are ignored, and the review lists them.
- At most **200 pilots** and **256 KB** per file. A larger file is refused
  before the review; split it and import the parts.
- Blank rows are ignored. Rows in the review and its warnings are numbered by the line of the file they start on, as a text editor shows it (the header is usually line 1).

| Column        | Required | Participant field | Notes                                                                                                 |
| ------------- | -------- | ----------------- | ----------------------------------------------------------------------------------------------------- |
| `first_name`  | yes      | First name        | A row without a first and last name is skipped, and the review says which                             |
| `last_name`   | yes      | Last name         |                                                                                                       |
| `email`       | no       | Email             | An address that is not valid is left blank, with a warning                                            |
| `fai_number`  | no       | FAI number        | `0` means none                                                                                        |
| `national_id` | no       | National ID       | `0` means none                                                                                        |
| `club`        | no       | Club              |                                                                                                       |
| `city`        | no       | City              |                                                                                                       |
| `state`       | no       | State             |                                                                                                       |
| `country`     | no       | Country           | The English name, or a three-letter code such as `USA`; unknown values are left blank, with a warning |

Put a value that contains a comma in double quotes, and write a double quote
inside it twice: `"Club ""A"", North"`.

## Matching and updating

Pilots are matched to your participants the same way as for a GliderScore
import: by email, then FAI number, then national ID. A name alone only ever
produces a "maybe the same person" that you decide on. A pilot who appears
twice in the file is flagged. Updating a participant never changes a name or
the detail it was matched on, a value in the file replaces the stored one, and
a blank never clears anything. When you link a "maybe the same person", an
FAI number or national ID the participant already has is never replaced, only
filled in when missing. Importing the same file again changes nothing.

## Finding pilot accounts (optional)

When you are signed in and online, the finished import offers **Find pilot
accounts**. Nothing is looked up until you press it.

- It asks the pilot directory about each pilot just added or updated that has
  an email, FAI number or national ID, and is not already linked. The
  directory only answers for pilots who chose **Let contest directors find
  me**, and only for an exact email, FAI number or national ID. A pilot who is
  not listed looks exactly like a pilot with no account, so you never learn
  that an account exists unless its pilot made it findable.
- A listed pilot counts as the same person only when their full name is also
  the same. If two listed pilots fit one row, or one listed pilot fits two
  rows, none of them is offered.
- You choose which accounts to link; they start ticked. Linking connects the
  pilot's account to your pilot entry. It does not change your entry. If the
  pilot later changes their details, you are offered the new details the usual
  way.
- The directory limits how many lookups one account can make (60 every ten
  minutes). A file near the 200 pilot limit can reach it. The step then stops,
  says how many pilots are left, and **Check the rest** continues a few
  minutes later.
- Offline or signed out, the step does not appear. You can still find pilots
  one at a time from the participant editor.
