<div align="center">

# Cafe POS, Billing & MySQL Automation System

**Full-Stack Kiosk Cashier Billing, Authenticated Admin Dashboard & Live MySQL Inventory Engine Powered by n8n & Docker**

[![MySQL 8.0](https://img.shields.io/badge/Database-MySQL_8.0_(cafe__pos)-00758F?style=for-the-badge&logo=mysql&logoColor=white)](#database-schema-cafe_pos)
[![n8n Workflows](https://img.shields.io/badge/Automation-2_n8n_Workflows_(24_Nodes)-EA4B71?style=for-the-badge&logo=n8n&logoColor=white)](#n8n-workflow-architecture)
[![Docker](https://img.shields.io/badge/Runtime-Docker_Container-2496ED?style=for-the-badge&logo=docker&logoColor=white)](#quick-start-docker--mysql)
[![Live Demo](https://img.shields.io/badge/LIVE_DEMO-Interactive_POS_%2B_n8n_%2B_SQL-FF5B1F?style=for-the-badge&logo=googlechrome&logoColor=white)](https://saimparacha3121-svg.github.io/portfolio/projects.html#cafe-pos)

**Engineered by [Saim Paracha](https://saimparacha3121-svg.github.io/portfolio/) · BS Artificial Intelligence @ NUST (Balochistan Campus, Quetta)**

</div>

---

## Overview

Small and campus cafés frequently rely on handwritten chits or disconnected spreadsheets to calculate bills and track remaining counter stock — leading to arithmetic errors during rush hours, overselling out-of-stock items, and unrecorded inventory drift.

**Cafe POS, Billing & MySQL Automation System** replaces manual registers with a containerized, database-driven Point-of-Sale and Admin suite built for the **Application of Information & Communication Technology (ICT)** course at **NUST**. It connects **two browser-accessible n8n Web Form workflows** running inside **Docker** directly to a live **MySQL (`cafe_pos`)** database:

1. **Frontend Kiosk Cashier Billing & Receipt (`Cafe POS - Billing & Receipt.json` — 12 Nodes):** Validates customer phone numbers via regex, queries live in-stock items (`stock_quantity > 0`) dynamically into the order dropdown, verifies sufficient inventory (`stock_quantity >= Quantity AND Quantity > 0`), persists customer and timestamped bill records (`DECIMAL(10,2)`), decrements MySQL stock atomically, and renders an instant itemized customer receipt.
2. **Authenticated Cafe Admin Panel (`Cafe POS - Admin Panel.json` — 12 Nodes):** Verifies admin credentials against the `admins` table, loads the full catalog (including zero-stock items needing replenishment), and routes management actions through a multi-branch `Switch` node to inspect live menu stock, audit historical orders, view customers, or update item stock levels without writing manual SQL queries.

> **Interactive Live Simulation:** Test the auto-filling frontend cashier form, watch the 12-node n8n workflow execute step-by-step, and observe live MySQL table mutations directly in your browser at **[saimparacha3121-svg.github.io/portfolio/projects.html#cafe-pos](https://saimparacha3121-svg.github.io/portfolio/projects.html#cafe-pos)**.

---

## Repository Structure

| File | Role & Contents |
| :--- | :--- |
| [`cafe_pos ict project.sql`](./cafe_pos%20ict%20project.sql) | Idempotent MySQL schema & seed script creating `cafe_pos` (`admins`, `customers`, `menu_items`, `order_summary`) and seeding 8 specialty coffee, croissant & cheesecake SKUs. |
| [`Cafe POS - Billing & Receipt.json`](./Cafe%20POS%20-%20Billing%20%26%20Receipt.json) | Exported 12-node n8n workflow powering customer intake, regex phone validation, dynamic in-stock menu loading, stock guardrails, MySQL writes, stock deduction & receipt generation. |
| [`Cafe POS - Admin Panel.json`](./Cafe%20POS%20-%20Admin%20Panel.json) | Exported 12-node n8n workflow powering SQL credential verification, `IF` gatekeeping, `Switch` action routing, live order/customer auditing & instant stock updates. |
| [`Cafe_POS_ICT_Project_Report.pdf`](./Cafe_POS_ICT_Project_Report.pdf) | Complete project documentation covering system architecture, relational schema design, workflow logic, MySQL Workbench verification & test captures. |

---

## System & n8n Workflow Architecture

### 1. Cashier Billing & Receipt Workflow (`12 Nodes`)

```mermaid
flowchart LR
    A["1. Billing Form<br/>(Name & Phone)"] --> B{"2. Valid Phone?<br/>^[0-9]{10,15}$"}
    B -- "False" --> C["3. Invalid Phone<br/>Completion Screen"]
    B -- "True" --> D["4. Load Live Menu<br/>SELECT WHERE stock > 0"]
    D --> E["5. Select Order Form<br/>(Item, Qty, Cash/Card)"]
    E --> F["6. Get Item & Price<br/>MySQL Lookup"]
    F --> G{"7. Check Stock<br/>stock >= Qty & Qty > 0"}
    G -- "False" --> H["8. Out of Stock<br/>Requested vs Available"]
    G -- "True" --> I["9. Save Customer<br/>INSERT customers"]
    I --> J["10. Save Order<br/>INSERT order_summary"]
    J --> K["11. Update Stock<br/>SET stock = stock - Qty"]
    K --> L["12. Show Cafe Receipt<br/>Bill + Remaining Stock"]
```

### 2. Authenticated Admin Panel Workflow (`12 Nodes`)

```mermaid
flowchart LR
    A["1. Admin Login Form<br/>(Username & Password)"] --> B["2. Verify Admin<br/>SELECT FROM admins"]
    B --> C{"3. Login Valid?<br/>admin_id exists"}
    C -- "False" --> D["4. Login Failed<br/>Access Refused"]
    C -- "True" --> E["5. Load Live Menu<br/>SELECT ALL items"]
    E --> F["6. Admin Options Form<br/>(Action, Item, Stock)"]
    F --> G{"7. Route Action<br/>(4-Way Switch)"}
    G -- "View Menu" --> H["8. SQL - View Menu"]
    G -- "View Orders" --> I["9. SQL - View Orders"]
    G -- "View Customers" --> J["10. SQL - View Customers"]
    G -- "Update Stock" --> K["11. SQL - Update Stock"]
    H & I & J & K --> L["12. Show Admin Result<br/>Formatted Report"]
```

---

## Database Schema (`cafe_pos`)

```mermaid
erDiagram
    ADMINS {
        int admin_id PK
        varchar username
        varchar password
    }
    CUSTOMERS {
        int customer_id PK
        varchar name
        varchar phone
    }
    MENU_ITEMS {
        int item_id PK
        varchar name
        varchar category
        decimal price
        int stock_quantity
    }
    ORDER_SUMMARY {
        int order_id PK
        varchar customer_name
        varchar phone_number
        varchar item_ordered
        decimal item_price
        int quantity
        varchar payment_method
        decimal total_amount
        datetime order_time
    }
```

### Initial Seed Catalog (`menu_items`)

| ID | Item Name | Category | Unit Price (PKR) | Initial Stock |
| :-: | :--- | :--- | --: | :-: |
| `1` | **Spanish Latte** | Coffee | Rs. 650.00 | `30` |
| `2` | **Iced Americano** | Coffee | Rs. 500.00 | `25` |
| `3` | **Flat White** | Coffee | Rs. 580.00 | `20` |
| `4` | **Classic Butter Croissant** | Croissant | Rs. 450.00 | `12` |
| `5` | **Almond Croissant** | Croissant | Rs. 550.00 | `8` |
| `6` | **Chocolate Croissant** | Croissant | Rs. 520.00 | `4` |
| `7` | **San Sebastian Cheesecake** | Cheesecake | Rs. 850.00 | `10` |
| `8` | **Lotus Biscoff Cheesecake** | Cheesecake | Rs. 900.00 | `3` |

---

## Verification Matrix

| Test Case | Input Payload | Expected System & MySQL Outcome | Status |
| :--- | :--- | :--- | :-: |
| **01 · Valid Cashier Order** | `Ali Khan`, `03001234567`, `Spanish Latte`, `Qty: 2`, `Cash` | `Rs. 1,300.00` saved to `order_summary`; `Spanish Latte` stock decrements `30 -> 28`; receipt rendered. | **PASS** |
| **02 · Out-of-Stock Guard** | `Lotus Biscoff Cheesecake` (`Stock: 3`), `Qty: 5` | `Check Stock` IF node blocks write; displays `Requested: 5 / Available: 3`; database unchanged. | **PASS** |
| **03 · Zero / Negative Qty** | Any menu item with `Qty: 0` | Blocked by `Quantity > 0` guardrail before customer or order insertion. | **PASS** |
| **04 · Phone Regex Gate** | Non-numeric or `< 10` digit phone string | `Valid Phone?` IF node (`^[0-9]{10,15}$`) halts order before MySQL menu query. | **PASS** |
| **05 · Unauthorized Admin** | Invalid credentials on `Admin Sign In` | `Login Valid?` node routes to `Login Failed` completion screen. | **PASS** |
| **06 · Live Stock Restock** | Admin updates `Chocolate Croissant` stock `4 -> 15` | `UPDATE menu_items` commits `15`; next cashier session immediately sees updated stock. | **PASS** |

---

## Quick Start (Docker + MySQL)

1. **Initialize the MySQL Database:**
   Open MySQL Workbench (or `mysql` CLI) on your host machine and execute [`cafe_pos ict project.sql`](./cafe_pos%20ict%20project.sql):
   ```bash
   mysql -u root -p < "cafe_pos ict project.sql"
   ```
2. **Launch n8n via Docker:**
   ```bash
   docker run -it --rm --name n8n -p 5678:5678 -v n8n_data:/home/node/.n8n docker.n8n.io/n8nio/n8n
   ```
3. **Import Both Workflows & Bind MySQL Credentials:**
   - Open `http://localhost:5678`, import **`Cafe POS - Billing & Receipt.json`** and **`Cafe POS - Admin Panel.json`**.
   - Configure a MySQL credential pointing to host `host.docker.internal`, database `cafe_pos`, port `3306`.
   - Toggle both workflows **Active** and open the Form Trigger production URLs to begin processing orders.

---

<div align="center">

**[Live Portfolio](https://saimparacha3121-svg.github.io/portfolio/)** · **[Interactive POS & MySQL Simulator](https://saimparacha3121-svg.github.io/portfolio/projects.html#cafe-pos)** · **[LinkedIn](https://www.linkedin.com/in/saim-paracha-5a327b353/)**

</div>
