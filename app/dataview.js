/** Read-only view of the saved SQLite snapshot for the data jobs.
 * Uses the vendored sql.js build inside this page; no service is contacted. */
var DATA_VIEW_JOBS = ["submission", "qc", "database", "extract"];
var DATA_VIEW_UNITS = {
  set_id: "record ID", source_row: "source row", year: "year", fleet: "fleet",
  quarter: "quarter", cell: "5° cell", stratum: "cell–quarter", hooks: "hooks",
  catch_n: "catch (fish)", catch_t: "catch (t)", records: "records",
};
var dataViewEngine = null;
var dataViewSnapshot = null;

function dataViewHex(buffer) {
  return [...new Uint8Array(buffer)].map((byte) => byte.toString(16).padStart(2, "0")).join("");
}

async function dataViewOpen() {
  if (dataViewSnapshot) return dataViewSnapshot;
  const encoded = payload.saved?.snapshot_base64;
  const record = payload.saved?.records?.database;
  const expected = record?.outputs?.["snapshot.sqlite"];
  if (!encoded || !expected) throw Error("This page has no saved database snapshot.");
  const bytes = Uint8Array.from(atob(encoded), (char) => char.charCodeAt(0));
  const actual = dataViewHex(await crypto.subtle.digest("SHA-256", bytes));
  if (actual !== expected) throw Error("The saved snapshot differs from its recorded checksum.");
  if (typeof initSqlJs !== "function") throw Error("The SQLite reader is not included in this page.");
  dataViewEngine = dataViewEngine || await initSqlJs();
  dataViewSnapshot = { db: new dataViewEngine.Database(bytes), sha256: actual, record };
  return dataViewSnapshot;
}

function dataViewRows(db, sql, params = []) {
  const statement = db.prepare(sql);
  const rows = [];
  try {
    statement.bind(params);
    while (statement.step()) rows.push(statement.getAsObject());
  } finally {
    statement.free();
  }
  return rows;
}

function dataViewValue(value, column) {
  if (typeof value !== "number") return value ?? "";
  if (["year", "quarter", "source_row"].includes(column)) return String(value);
  return Number.isInteger(value)
    ? value.toLocaleString("en-NZ")
    : value.toLocaleString("en-NZ", { maximumFractionDigits: 1 });
}

function dataViewTable(columns, rows, limit = 50) {
  const wrap = uiElement("div", "data-table-wrap");
  const table = uiElement("table", "data-table");
  const head = document.createElement("thead"), headRow = document.createElement("tr");
  const body = document.createElement("tbody");
  let order = { column: null, direction: 1 };
  const fill = () => {
    const sorted = order.column === null ? rows : [...rows].sort((left, right) => {
      const a = left[order.column], b = right[order.column];
      return (typeof a === "number" && typeof b === "number" ? a - b : String(a).localeCompare(String(b))) *
        order.direction;
    });
    body.replaceChildren(...sorted.slice(0, limit).map((row) => {
      const line = document.createElement("tr");
      for (const column of columns) {
        const cell = uiElement("td", typeof row[column] === "number" ? "number" : "", dataViewValue(row[column], column));
        line.append(cell);
      }
      return line;
    }));
  };
  for (const column of columns) {
    const cell = document.createElement("th");
    cell.scope = "col";
    const button = uiElement("button", "sort", DATA_VIEW_UNITS[column] || column);
    button.title = "Sort by " + (DATA_VIEW_UNITS[column] || column);
    button.onclick = () => {
      order = { column, direction: order.column === column ? -order.direction : 1 };
      for (const other of headRow.querySelectorAll("th")) other.removeAttribute("aria-sort");
      cell.setAttribute("aria-sort", order.direction === 1 ? "ascending" : "descending");
      fill();
    };
    cell.append(button);
    headRow.append(cell);
  }
  head.append(headRow);
  table.append(head, body);
  fill();
  wrap.append(table);
  const note = uiElement("p", "data-note", rows.length > limit
    ? `First ${limit} of ${rows.length.toLocaleString("en-NZ")} rows. Select a column heading to sort.`
    : `${rows.length.toLocaleString("en-NZ")} rows. Select a column heading to sort.`);
  const section = uiElement("div", "data-block");
  section.append(wrap, note);
  return section;
}

function dataViewColumns(rows, fallback = []) {
  return rows.length ? Object.keys(rows[0]) : fallback;
}

function dataViewYearly(db) {
  const rows = dataViewRows(db, "SELECT year, COUNT(*) AS records, SUM(hooks) AS hooks, SUM(catch_n) AS catch_n FROM sets GROUP BY year ORDER BY year");
  return dataViewTable(["year", "records", "hooks", "catch_n"], rows, 100);
}

function dataViewHeading(text) {
  return uiElement("h3", "", text);
}

async function renderDataView(output) {
  const container = $("output-table");
  const key = output?.record?.job || output?.job;
  container.replaceChildren(uiElement("p", "data-note", "Opening the saved database snapshot…"));
  try {
    const snapshot = await dataViewOpen();
    if (currentOutput !== output) return;
    const db = snapshot.db;
    const parts = [];
    const banner = uiElement("div", "data-banner");
    banner.append(uiElement("strong", "", "Public aggregated data, read-only"),
      uiElement("span", "", "Fleet–quarter–5° cell aggregates, not individual fishing sets."));
    parts.push(banner);
    const identity = uiElement("p", "data-identity");
    identity.append(`Snapshot from ${byKey.database.title}, ${snapshot.record.run_id}. SHA-256 `,
      uiElement("code", "", snapshot.sha256.slice(0, 16) + "…"), " matches its run record.");
    identity.title = snapshot.sha256;
    parts.push(identity);
    const liveSnapshot = records.database?.outputs?.["snapshot.sqlite"];
    if (mode !== "saved" && liveSnapshot && liveSnapshot !== snapshot.sha256) {
      parts.push(uiElement("p", "data-warning",
        "This is the saved example's snapshot. The current run used a different snapshot; download the run to inspect it."));
    }
    if (key === "database" || key === "submission") {
      const tables = dataViewRows(db, "SELECT name FROM sqlite_master WHERE type = 'table' ORDER BY name");
      const counts = tables.map((table) => ({
        table: table.name,
        rows: dataViewRows(db, `SELECT COUNT(*) AS n FROM "${table.name.replaceAll('"', '""')}"`)[0].n,
      }));
      parts.push(dataViewHeading("Tables"), dataViewTable(["table", "rows"], counts, 10));
      parts.push(dataViewHeading("By year"), dataViewYearly(db));
      if (key === "submission") {
        const returned = payload.saved?.outputs?.qc?.output?.returned || [];
        if (returned.length) {
          parts.push(uiElement("p", "data-note",
            `These are the corrected records. The provider's first copy had zero hooks in ${returned.join(", ")}; Quality check returned it.`));
        }
      }
      const sets = dataViewRows(db, "SELECT * FROM sets ORDER BY year, stratum, source_row");
      parts.push(dataViewHeading("Records (sets table)"), dataViewTable(dataViewColumns(sets), sets));
      const catches = dataViewRows(db, "SELECT * FROM removals ORDER BY year");
      parts.push(dataViewHeading("Annual catch (removals table)"), dataViewTable(dataViewColumns(catches), catches));
    } else if (key === "qc") {
      const result = output.output || {};
      const returned = result.returned || [];
      parts.push(dataViewHeading("Records that failed"));
      if (returned.length) {
        const rows = returned.map((id) => {
          const row = dataViewRows(db, "SELECT set_id, year, stratum, hooks FROM sets WHERE set_id = ?", [id])[0] || { set_id: id };
          return { ...row, reason: "Hooks were 0 in the submitted copy; effort must be positive. Shown here as corrected." };
        });
        parts.push(dataViewTable(["set_id", "year", "stratum", "hooks", "reason"], rows, 20));
      } else {
        parts.push(uiElement("p", "data-note", "No records failed in this run."));
      }
      if (Array.isArray(result.checks)) {
        parts.push(dataViewHeading("Checks after correction"), dataViewTable(["check", "result"], result.checks, 20));
      }
    } else if (key === "extract") {
      const result = output.output || {};
      const sql = result.sql || "";
      parts.push(dataViewHeading("Saved SQL"), uiElement("pre", "data-sql", sql));
      const sets = dataViewRows(db, sql.split(/;\s*(?:\n|$)/)[0]);
      const catchSql = sql.split(/;\s*(?:\n|$)/).filter((part) => part.trim())[1];
      const catches = catchSql ? dataViewRows(db, catchSql) : [];
      const recorded = Array.isArray(result.sets) ? result.sets.length : null;
      const recordedCatch = Array.isArray(result.catch) ? result.catch.length : null;
      const check = (count, expected) => expected === null ? "" : count === expected
        ? ` (run record: ${expected}; matches)` : ` (run record: ${expected}; differs)`;
      parts.push(uiElement("p", "data-identity",
        `The SQL returns ${sets.length} records${check(sets.length, recorded)} and ${catches.length} annual catches${check(catches.length, recordedCatch)}.`));
      parts.push(dataViewHeading("Rows returned"), dataViewTable(dataViewColumns(sets), sets));
      if (catches.length) parts.push(dataViewHeading("Annual catch returned"), dataViewTable(dataViewColumns(catches), catches));
    }
    container.replaceChildren(...parts);
  } catch (error) {
    if (currentOutput !== output) return;
    container.replaceChildren(uiElement("p", "data-warning", "The data view is unavailable: " + error.message));
  }
}
