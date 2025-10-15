# Advanced SQL Sandbox

A lightweight, portable sandbox for practicing advanced SQL concepts using Python and SQLite. This project provides a ready-to-run Jupyter notebook that creates an in-memory sample database, populates it with realistic test data (using Faker), and contains many example queries and analytics patterns you can explore and modify.

Key goals
- Make it dead-simple to experiment with advanced SQL (window functions, CTEs, recursive queries, cohort analysis, retention, MoM growth, etc.).
- Use only lightweight, widely-available tools so you can run locally with minimal setup.
- Provide readable example queries so learners can copy, tweak, and extend them.

What’s included
- `sql_sandbox.ipynb` — the main Jupyter notebook that: creates an in-memory SQLite database; defines tables (Customers, Products, Orders, OrderItems); populates them with synthetic data; and runs example queries.
- Example queries in the notebook include:
  - Window function ranking (RANK) to find top customers by spend
  - Two methods to get each customer’s latest order date (aggregation vs window functions)
  - Recursive CTE example for running totals by date
  - Customer retention analysis (repeat purchases)
  - Monthly sales by category and month-over-month growth using LAG()
  - Simple cohort analysis showing retention percent by cohort month

Dependencies
- Python 3.8+ (3.10+ recommended)
- pandas
- faker
- jupyter (or run the notebook in VS Code’s Notebook interface)

SQLite is included with the Python standard library (`sqlite3`), so no extra DB server is required.

Quick start
1. Create and/or activate a Python virtual environment (recommended).
2. Install the small set of dependencies:

	pip install pandas faker jupyter

3. Open the notebook in Jupyter or VS Code:

	- In a terminal: `jupyter notebook "sql_sandbox.ipynb"` and run the cells.
	- Or open `sql_sandbox.ipynb` directly in VS Code and run cells from the Notebook UI.

4. Explore and edit queries: the notebook creates an in-memory database by default. If you want a persistent file DB, change the connection line in the notebook (e.g., `sqlite3.connect('sandbox.db')`).

Notes and tips
- The notebook seeds Faker and Python’s random module for reproducible sample data; change or remove the seed to generate different datasets.
- The SQL examples aim to be portable, but a few advanced features (window functions, recursive CTEs) depend on your SQLite version. Recent Python distributions include a modern SQLite build that supports these features.
- Use the notebook as a learning playground: copy queries into new cells, add more tables, or adapt the schema to mimic your own data.

Contributing
- This is intended as an educational sandbox. Feel free to open issues or submit improvements (more examples, additional tables, sample data shapes).

License
- Public domain / MIT-style: reuse freely for teaching and learning.

Enjoy practicing!

