import os
import mysql.connector
import matplotlib.pyplot as plt
import matplotlib.patches as mpatches
import numpy as np
from dotenv import load_dotenv

load_dotenv()  # reads variables from a local .env file (not committed to git)

# Database connection parameters — pulled from environment variables
DB_CONFIG = {
    "host":     os.environ.get("DB_HOST", "localhost"),
    "port":     int(os.environ.get("DB_PORT", 3306)),
    "user":     os.environ.get("DB_USER", "root"),
    "password": os.environ.get("DB_PASSWORD"),
    "database": os.environ.get("DB_NAME", "Revised_Insight_Edge_Consulting"),
}

if not DB_CONFIG["password"]:
    raise RuntimeError(
        "DB_PASSWORD not set. Create a .env file with DB_PASSWORD=... "
        "or set it as an environment variable before running this script."
    )

conn = mysql.connector.connect(**DB_CONFIG)
cur  = conn.cursor()

# Graph styling constants
COLOR_DUE  = "#4F86C6"   # steel blue  → has due date
COLOR_NO   = "#F4845F"   # warm coral  → no due date
BG         = "#F7F8FA"
GRID       = "#E0E3EA"
TITLE_FONT = {"fontsize": 14, "fontweight": "bold", "color": "#1E2A3A"}
LABEL_FONT = {"fontsize": 10, "color": "#3A4558"}

# GRAPH 1 — Top 20 Longest Projects by Duration (with vs. without due date)

cur.execute("""
    SELECT
        Name,
        StartDate,
        EndDate,
        CASE
            WHEN EndDate IS NULL
                THEN DATEDIFF('2025-01-01', StartDate)
            ELSE DATEDIFF(EndDate, StartDate)
        END AS days,
        CASE WHEN EndDate IS NOT NULL THEN 1 ELSE 0 END AS has_due
    FROM project
    ORDER BY days DESC
    LIMIT 20
""")
rows1 = cur.fetchall()

names1  = [r[0] for r in rows1]
days1   = [r[3] for r in rows1]
colors1 = [COLOR_DUE if r[4] else COLOR_NO for r in rows1]

fig1, ax1 = plt.subplots(figsize=(13, 8), facecolor=BG)
ax1.set_facecolor(BG)

bars1 = ax1.barh(range(len(names1)), days1,
                 color=colors1, edgecolor="white", linewidth=0.6, height=0.7)

for bar, d in zip(bars1, days1):
    ax1.text(d + 5, bar.get_y() + bar.get_height() / 2,
             f"{int(d)} days", va="center", fontsize=8.5, color="#3A4558")

ax1.set_yticks(range(len(names1)))
ax1.set_yticklabels(names1, fontsize=9, color="#3A4558")
ax1.invert_yaxis()
ax1.set_xlabel("Duration (days)", **LABEL_FONT)
ax1.set_title("Top 20 Longest Projects by Duration", **TITLE_FONT, pad=14)
ax1.axvline(0, color="#999", linewidth=0.5)
ax1.grid(axis="x", color=GRID, linewidth=0.8, linestyle="--")
ax1.spines[["top", "right", "left"]].set_visible(False)
ax1.tick_params(axis="both", length=0)

legend_patches = [
    mpatches.Patch(color=COLOR_DUE, label="Has Due Date"),
    mpatches.Patch(color=COLOR_NO,  label="No Due Date (duration to 2025-01-01)"),
]
ax1.legend(handles=legend_patches, loc="lower right", framealpha=0.9, fontsize=9)

plt.tight_layout()
fig1.savefig("graph1_top20_duration.png", dpi=150, bbox_inches="tight")
plt.close()
print("graph1_top20_duration.png saved")

# GRAPH 2 — Average Duration: With Due Date vs. Without Due Date

cur.execute("""
    SELECT
        CASE
            WHEN EndDate IS NOT NULL THEN 'Has Due Date'
            ELSE 'No Due Date'
        END AS grp,
        AVG(
            CASE
                WHEN EndDate IS NULL
                    THEN DATEDIFF('2025-01-01', StartDate)
                ELSE DATEDIFF(EndDate, StartDate)
            END
        ) AS avg_days,
        COUNT(*) AS cnt
    FROM project
    GROUP BY grp
""")
rows2 = cur.fetchall()

labels2 = [r[0] for r in rows2]
avgs2   = [float(r[1]) for r in rows2]
counts2 = [r[2] for r in rows2]
colors2 = [COLOR_DUE if "Has" in r[0] else COLOR_NO for r in rows2]

fig2, ax2 = plt.subplots(figsize=(8, 6), facecolor=BG)
ax2.set_facecolor(BG)

xpos  = np.arange(len(labels2))
bars2 = ax2.bar(xpos, avgs2, width=0.5,
                color=colors2, edgecolor="white", linewidth=0.8)

for bar, avg, cnt in zip(bars2, avgs2, counts2):
    ax2.text(bar.get_x() + bar.get_width() / 2, avg + 2,
             f"{avg:.0f} days\n(n={cnt})",
             ha="center", va="bottom", fontsize=11,
             fontweight="bold", color="#1E2A3A")

ax2.set_xticks(xpos)
ax2.set_xticklabels(labels2, fontsize=12, color="#3A4558")
ax2.set_ylabel("Average Duration (days)", **LABEL_FONT)
ax2.set_title("Average Project Duration\nWith Due Date vs. Without Due Date",
              **TITLE_FONT, pad=14)
ax2.grid(axis="y", color=GRID, linewidth=0.8, linestyle="--")
ax2.spines[["top", "right", "left"]].set_visible(False)
ax2.tick_params(axis="both", length=0)
ax2.set_ylim(0, max(avgs2) * 1.25)

plt.tight_layout()
fig2.savefig("graph2_avg_duration.png", dpi=150, bbox_inches="tight")
plt.close()
print("graph2_avg_duration.png saved")

# GRAPH 3 — Budget: Top 10 No-Due-Date vs Top 10 With-Due-Date

cur.execute("""
    SELECT Name, BudgetAmount
    FROM project
    WHERE EndDate IS NULL
    ORDER BY BudgetAmount DESC
    LIMIT 10
""")
no_due = cur.fetchall()

cur.execute("""
    SELECT Name, BudgetAmount
    FROM project
    WHERE EndDate IS NOT NULL
    ORDER BY BudgetAmount DESC
    LIMIT 10
""")
with_due = cur.fetchall()

def shorten(name, maxlen=28):
    return name if len(name) <= maxlen else name[: maxlen - 1] + "…"

fig3, (ax_l, ax_r) = plt.subplots(1, 2, figsize=(16, 7), facecolor=BG)

for ax, data, color, title in [
    (ax_l, no_due,   COLOR_NO,  "Top 10 by Budget — No Due Date"),
    (ax_r, with_due, COLOR_DUE, "Top 10 by Budget — Has Due Date"),
]:
    ax.set_facecolor(BG)
    names   = [shorten(r[0]) for r in data]
    amounts = [float(r[1])   for r in data]

    bars3 = ax.barh(range(len(names)), amounts,
                    color=color, edgecolor="white", linewidth=0.6, height=0.7)
    ax.set_yticks(range(len(names)))
    ax.set_yticklabels(names, fontsize=9, color="#3A4558")
    ax.invert_yaxis()
    ax.set_xlabel("Budget Amount ($)", **LABEL_FONT)
    ax.set_title(title, **TITLE_FONT, pad=12)
    ax.grid(axis="x", color=GRID, linewidth=0.8, linestyle="--")
    ax.spines[["top", "right", "left"]].set_visible(False)
    ax.tick_params(axis="both", length=0)
    ax.xaxis.set_major_formatter(
        plt.FuncFormatter(lambda x, _: f"${x/1000:.0f}K")
    )

    for bar, amt in zip(bars3, amounts):
        ax.text(amt + 1000, bar.get_y() + bar.get_height() / 2,
                f"${amt/1000:.0f}K", va="center", fontsize=8.5, color="#3A4558")

fig3.suptitle(
    "Budget Comparison: Top 10 Projects With vs. Without a Due Date",
    fontsize=14, fontweight="bold", color="#1E2A3A", y=1.01,
)
plt.tight_layout()
fig3.savefig("graph3_budget_comparison.png", dpi=150, bbox_inches="tight")
plt.close()
print("graph3_budget_comparison.png saved")

# Close database connection

cur.close()
conn.close()
print("\nAll 3 charts generated successfully.")