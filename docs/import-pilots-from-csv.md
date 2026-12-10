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

| Column        | Required | Participant field | Notes                                                                    |
| ------------- | -------- | ----------------- | ------------------------------------------------------------------------ |
| `first_name`  | yes      | First name        | A row without a first and last name is skipped, and the review says which |
| `last_name`   | yes      | Last name         |                                                                          |
| `email`       | no       | Email             | An address that is not valid is left blank, with a warning               |
| `fai_number`  | no       | FAI number        | `0` means none                                                           |
| `national_id` | no       | National ID       | `0` means none                                                           |
| `club`        | no       | Club              |                                                                          |
| `city`        | no       | City              |                                                                          |
| `state`       | no       | State             |                                                                          |
| `country`     | no       | Country           | The English name, or a three-letter code such as `USA`; unknown values are left blank, with a warning |

Put a value that contains a comma in double quotes, and write a double quote
inside it twice: `"Club ""A"", North"`.

## Matching and updating

Pilots are matched to your participants the same way as for a GliderScore
import: by email, then FAI number, then national ID. A name alone only ever
produces a "maybe the same person" that you decide on. A pilot who appears
twice in the file is flagged. Updating a participant never changes a name or
the detail it was matched on, a value in the file replaces the stored one, and
a blank never clears anything. Importing the same file again changes nothing.
