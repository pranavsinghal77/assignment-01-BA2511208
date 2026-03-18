## Anomaly Analysis

The source file `orders_flat.csv` is a fully denormalized table that stores customer, product, sales representative, and order information in a single flat structure. This design introduces three classic database anomalies.

### Insert Anomaly

**Definition:** An insert anomaly occurs when certain facts cannot be recorded without the existence of other unrelated data.

**Example from orders_flat.csv:**
Suppose the company hires a new sales representative — say **SR04, Meena Patel** (meena@corp.com, Chennai Office). There is no way to store her details in the flat table unless she is associated with at least one order. The columns `sales_rep_id`, `sales_rep_name`, `sales_rep_email`, and `office_address` only exist within order rows. If no customer has yet placed an order with SR04, her record simply cannot be inserted. The same applies to a new product — for instance, a new product **P009 (Gaming Mouse, Electronics, ₹1,500)** cannot be added to the system until at least one customer orders it.

### Update Anomaly

**Definition:** An update anomaly occurs when modifying a single logical fact requires updating multiple rows, and failing to update all of them creates inconsistency.

**Example from orders_flat.csv:**
Product **P007 (Pen Set)** with `unit_price = 250` appears in **27 rows** — including ORD1114, ORD1153, ORD1118, ORD1132, ORD1037, and many more. If the company decides to change the price of Pen Set from ₹250 to ₹275, every one of those 27 rows must be updated. If even one row is missed, the database will contain two conflicting prices for the same product — a direct inconsistency that would corrupt any pricing reports or order summaries.

Similarly, if Sales Representative **SR01 (Deepak Joshi)** changes his email from `deepak@corp.com` to `deepak.joshi@corp.com`, every order handled by SR01 must be updated — spanning dozens of rows across the table.

### Delete Anomaly

**Definition:** A delete anomaly occurs when deleting a row removes more information than intended — specifically, deleting one entity's data inadvertently erases another entity's data.

**Example from orders_flat.csv:**
Consider customer **C008 (Kavya Rao, kavya@gmail.com, Hyderabad)**. If her orders were cancelled and deleted from the system for business reasons, every row with `customer_id = C008` would be removed. This means all information about Kavya Rao — her email, city, and customer ID — would be permanently lost, even if the company still needs that record for future reference, marketing, or audit purposes.

Similarly, if all orders involving product **P001 (Laptop)** were removed, the product's details (`category = Electronics`, `unit_price = 55000`) would vanish from the database entirely.

---

## Normalization Justification

**"Your manager argues that keeping everything in one table is simpler and normalization is over-engineering. Using specific examples from the dataset, defend or refute this position."**

While the manager's concern is understandable — a single flat file is easy to query with a basic `SELECT *` — the practical reality with `orders_flat.csv` demonstrates that denormalization introduces serious, measurable risks that outweigh its simplicity benefits.

The most visible problem is data redundancy. Product P007 (Pen Set, Stationery, ₹250) is repeated across 27 rows. Customer C002 (Priya Sharma, priya@gmail.com, Delhi) appears in 21 rows. Sales representative SR01 (Deepak Joshi, deepak@corp.com, Mumbai HQ) is duplicated throughout the table. This redundancy wastes storage but more critically creates the anomaly traps described above.

The business cost becomes real during operations. A simple price update for Pen Set — changing ₹250 to ₹275 — requires modifying 27 rows in an atomic transaction. In a high-throughput system with concurrent writes, the probability of partial updates causing price inconsistencies is non-trivial. A normalized `products` table fixes this to a single-row update.

Furthermore, the flat structure makes certain questions impossible to answer. The manager cannot ask "Which products are in our catalog but haven't been ordered yet?" because there is no product catalog independent of orders — products only exist if they have been ordered. This is not a theoretical concern; it is a direct operational gap for inventory planning.

The overhead of normalization — writing four `JOIN` statements instead of one `SELECT *` — is a one-time design cost that modern query optimizers handle efficiently. The cost of anomalies — corrupted data, inconsistent reports, and loss of business-critical records — is recurring and potentially catastrophic. Normalization is therefore not over-engineering; it is the minimum viable data integrity guarantee for a retail system of any real scale.
