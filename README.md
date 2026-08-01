# 📚 Amazon Top 100 Best-Selling Books Analysis

**Final Capstone Project** — Ilaha Bayramzada

An end-to-end data analytics project: data modeling (ERD), business analysis and data quality checks with SQL, a Tableau dashboard, and a Generative AI (RAG) based book recommendation assistant.

---

## 🎯 Project Goal

Using data on 100 trending books on Amazon and their reviews, this project:
- Explores the relationship between price, rating, and profitability across genres,
- Identifies seasonal patterns in reader activity,
- Measures data quality,
- Builds an AI assistant that recommends and discusses books.

## 🗂️ Data Source

[Kaggle — Top 200 Trending Books with Reviews](https://www.kaggle.com/datasets/anshtanwar/top-200-trending-books-with-reviews)

Two files were used: `Top-100 Trending Books.csv` and `customer reviews.csv`.

## 🧩 Data Modeling (ERD)

A relational structure made up of three tables:

- **Genres** (`genre_id` PK)
- **Books** (`book_id` PK, `genre_id` FK)
- **Reviews** (`review_id` PK, `book_id` FK)

ERD diagram: [`images/ERD.png`](images/ERD.png)

## 🛢️ SQL Analysis (Oracle)

Found in `sql/Data_Analysis___Quality.sql`:

**Business questions:**
1. Do higher-priced genres receive lower ratings?
2. Which genre is the most profitable?
3. Do readers read more during summer breaks or winter evenings?

**Data Quality checks** — Completeness, Uniqueness, Validity, and Consistency were calculated for each Critical Data Element (CDE), with a DQ Score computed for each (average score: **98.5**).

## 📊 Tableau Dashboard

`dashboard/Amazon_Top_100_Best-Selling_Books_Analysis.twbx`

Includes:
- KPI cards for most productive year, most-reviewed book, top-earning author
- Genre-level comparison of price, rating, and revenue (bubble chart)
- Monthly review activity (seasonal trend)
- Top 5 authors, price range distribution, rating distribution

## 🤖 Generative AI — Book Advisor

`notebooks/BookAdviser_-_GenAI.ipynb`

A RAG (Retrieval-Augmented Generation) system built with Python and the Google Gemini API:
- Book and review data is converted into embeddings
- Cosine similarity retrieves the most relevant context for a user's question
- An `ask()` function generates real-time responses

Sample questions and answers: [`images/Gen_AI_output1.png`](images/Gen_AI_output1.png), [`images/Gen_AI_output2.png`](images/Gen_AI_output2.png)

## 🛠️ Tech Stack

| Category | Tool |
|---|---|
| Data Modeling | ERD (draw.io) |
| Database | Oracle SQL |
| Visualization | Tableau |
| Generative AI | Python, Google Gemini API |
| Data | Excel (.xlsx) |

## 📁 Repository Structure

```
├── data/           → books.xlsx, genres.xlsx, reviews.xlsx
├── sql/            → SQL queries (business analysis + data quality)
├── notebooks/       → GenAI book advisor notebook
├── dashboard/       → Tableau .twbx file
├── docs/           → Full presentation (PDF) and data source
└── images/         → ERD, DQ results, GenAI outputs
```

## 📄 Full Presentation

Complete analysis results and explanations: [`docs/Amazon_Top_100_Books_Analysis.pdf`](docs/Amazon_Top_100_Books_Analysis.pdf)

---

**Author:** Ilaha Bayramzada
