# Data Dictionary — BPI Challenge 2019 (`stg.bpi_2019_raw`)

**Source Table:** `BPI_Challenge_2019.stg.bpi_2019_raw` (`1,595,923` rows, 22 `NVARCHAR(100)` columns)  
**Note:** Meanings marked *(Inferred)* are based on column names and are not confirmed by the publisher.

---

## 1. Column Inventory (22 Columns)

| # | SQL Column | CSV Header | Level | Business Meaning |
|---:|---|---|---|---|
| 1 | `event_id` | `eventID ` | Event | Unique event identifier. |
| 2 | `case_spend_area_text` | `case Spend area text` | Case | High-level procurement spend category (e.g., `Sales`, `Packaging`, `Additives`). |
| 3 | `case_company` | `case Company` | Case | Anonymized subsidiary/company code (e.g., `companyID_0000`). |
| 4 | `case_document_type` | `case Document Type` | Case | Purchasing document type (e.g., `Standard PO`, `Framework order`). |
| 5 | `case_sub_spend_area_text` | `case Sub spend area text` | Case | Detailed spend subcategory (e.g., `Products for Resale`, `Labels`). |
| 6 | `case_purchasing_document` | `case Purchasing Document` | Case | Anonymized/masked Purchase Order (PO) document number. |
| 7 | `case_purch_doc_category` | `case Purch. Doc. Category name` | Case | Document category (e.g., `Purchase order`). |
| 8 | `case_vendor` | `case Vendor` | Case | Anonymized vendor ID (e.g., `vendorID_0670`). |
| 9 | `case_item_type` | `case Item Type` | Case | Line-item type (e.g., `Standard`, `Service`, `Consignment`). |
| 10 | `case_item_category` | `case Item Category` | Case | Purchasing matching category (`3-way match, invoice before GR`, `3-way match, invoice after GR`, `2-way match`, `Consignment`). |
| 11 | `case_spend_classification` | `case Spend classification text` | Case | Spend classification code (e.g., `NPR` = Non-Product Related, `PR` = Product Related, `OTHER` *(Inferred)*). |
| 12 | `case_source` | `case Source` | Case | Anonymized ERP/source system ID (e.g., `sourceSystemID_0000`). |
| 13 | `case_name` | `case Name` | Case | Anonymized vendor name (e.g., `vendor_0645`). |
| 14 | `case_gr_based_inv_verif` | `case GR-Based Inv. Verif.` | Case | Boolean flag (`true`/`false`) indicating whether Goods-Receipt-Based Invoice Verification is active. |
| 15 | `case_item` | `case Item` | Case | Zero-padded PO line-item number (e.g., `00010`, `00020`). |
| 16 | `case_concept_name` | `case concept:name` | Case | **Case ID**: composite key `case_purchasing_document` + `_` + `case_item` (e.g., `4507004931_00020`). |
| 17 | `case_goods_receipt` | `case Goods Receipt` | Case | Boolean flag (`true`/`false`) indicating whether a Goods Receipt is required. |
| 18 | `event_user` | `event User` | Event | Anonymized user/batch actor (`user_xxx`, `batch_xx`, or `NONE`). |
| 19 | `event_org_resource` | `event org:resource` | Event | Organizational resource executing the event (often mirrors `event_user`; includes `NONE`). |
| 20 | `event_concept_name` | `event concept:name` | Event | **Activity name** (e.g., `Vendor creates invoice`, `Record Goods Receipt`, `Clear Invoice`). |
| 21 | `event_cumulative_net_worth` | `event Cumulative net worth (EUR)` | Event | Monetary value in EUR associated with the event. |
| 22 | `event_timestamp` | `event time:timestamp` | Event | Event timestamp (`DD-MM-YYYY HH:mm:ss.fff` in raw text). |

---

## 2. Dataset Grain

- **One row = One Process Event** (`event_id`) occurring on a **Purchase Order Line Item** (`case_concept_name`).
- **Case Grain:** `case_concept_name` (`case_purchasing_document` + `_` + `case_item`), meaning a single PO (`case_purchasing_document`) can have multiple line items (`case_item`), and each line item has multiple chronological events.
- **Aggregation Rule:** Never sum `case`-level attributes across event rows without deduplicating to `case_concept_name` first.

---

## 3. Key Identifiers & Relationships

- `event_id`: Primary event key (candidate PK).
- `case_concept_name`: Primary case key (PO line item), formed from `case_purchasing_document` + `case_item`.
- `case_vendor` / `case_name`: Vendor ID and anonymized vendor name.
- `case_item_category` + `case_gr_based_inv_verif` + `case_goods_receipt` + `case_item_type`: Define the four purchasing process categories.

---

## 4. Main Event Types & Business Categories

- **Four Purchasing Categories:**
  1. `3-way match, invoice after GR` (`GR = true`, `GR-based IV = true`)
  2. `3-way match, invoice before GR` (`GR = true`, `GR-based IV = false`)
  3. `2-way match` (`GR = false`, `GR-based IV = false`)
  4. `Consignment` (`GR = true`, `GR-based IV = false`, consignment item type)
- **Observed Event Types:** `Vendor creates invoice`, `Vendor creates debit memo`, `Record Goods Receipt`, `Clear Invoice` (all 42 activities are profiled in `sql/04_validate_raw_data.sql` and `sql/03_exploratory_data_analysis/02_activity_frequencies.sql`).

---

## 5. Missing Values, Anonymization & Limitations

- **Anonymization:** Company, vendor, source system, and user IDs are masked; event values may be anonymized.
- **Missing Users:** `event_user` and `event_org_resource` use literal `'NONE'` for missing actors, alongside `batch_xx` (automated) and `user_xxx` (human).
- **Omitted Workflows:** High-level upfront PO and invoice approval workflows are largely absent from the log.
- **Multiplicity:** A single PO line item can have multiple goods receipts and multiple invoices.

---

## 6. Analytical Opportunities (T-SQL)

- **Q1 (Process Models):** Reconstruct activity sequences and top variants per `case_item_category` using `ROW_NUMBER()`, `LEAD()`, `LAG()`, and `STRING_AGG()`.
- **Q2 (Throughput):** Measure cycle times (`DATEDIFF`, `PERCENTILE_CONT`) between PO creation, GR, invoice receipt, and clearing.
- **Q3 (Deviations & Rework):** Detect unblocked invoices without GR, value mismatches, unexpected events on consignment/2-way items, and repeated change/rework events.
