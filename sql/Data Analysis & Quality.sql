CREATE TABLE genres (
    genre_id   INT          PRIMARY KEY,
    genre_name VARCHAR(100) NOT NULL
);

CREATE TABLE books (
    book_id      NUMBER PRIMARY KEY,
    book_title   VARCHAR2(300) NOT NULL,
    author       VARCHAR2(200),
    publish_year NUMBER,
    price        NUMBER(10,2),
    avg_rating   NUMBER(5,2),
    genre_id     NUMBER,
    url          VARCHAR2(1000),
    CONSTRAINT fk_books_genre FOREIGN KEY (genre_id)
    REFERENCES genres(genre_id)
);

CREATE TABLE reviews (
    review_id       NUMBER PRIMARY KEY,
    book_id         NUMBER NOT NULL,
    reviewer        VARCHAR2(200),
    review_title    VARCHAR2(300),
    reviewer_rating NUMBER CHECK (reviewer_rating BETWEEN 1 AND 5),
    review_text     CLOB,
    is_verified     NUMBER(1) CHECK (is_verified IN (0,1)),
    review_date     DATE,
    CONSTRAINT fk_reviews_book  FOREIGN KEY (book_id)
        REFERENCES books(book_id)
);

---BİZNES SUALLARI
--Sual 1: Yüksək qiymətli janrlar daha aşağı reytinq alır?
select g.genre_name,count(b.book_id) as book_count,round(avg(b.avg_rating), 2) as avg_rating
from books b
join genres g
    on b.genre_id = g.genre_id
group by g.genre_name
having count(b.book_id) >= 2
order by avg_rating desc
fetch first 5 rows only;

--Children's Literature və Picture Books janrları həm yüksək orta reytinq, həm də çox sayda kitabla ən güclü performans göstərir. 
--Bu isə bu janrlara oxucu tələbatının yüksək olduğunu göstərir və gələcəkdə müştəri məmnuniyyəti üçün bu kateqoriyalarda kitab sayı artırıla bilər.

--Sual 2. Ən gəlirli janr hansıdır?
select g.genre_name,round(sum(b.price), 2) as total_revenue,count(b.book_id) as total_books
from books b
join genres g
    on b.genre_id = g.genre_id
group by g.genre_name
order by total_revenue desc
fetch first 5 rows only;

--Fantasy janrı az kitab sayı ilə ən yüksək ümumi gəlir əldə edib. 
--Children's Literature isə 2x kitab sayı ilə yaxın gəlir toplayıb. 
--Burdan belə çıxırki gəlir birbaşa kitab qiymətindən asılıdı saydan yox. 
--Gəlirlərin artması üçün children janrında kitabların qiymətini 2-3 dollar artırmaq olar. 

--Sual 3.Oxucular yay tətilində, yoxsa qış axşamlarında daha çox oxuyur?
select extract(month from r.review_date) as review_month,to_char(r.review_date, 'Month') as month_name,count(distinct r.book_id) as unique_books,
    count(r.review_id) as review_count
from reviews r
where r.review_date <= current_date
group by
    extract(month from r.review_date),
    to_char(r.review_date, 'Month')
order by review_month;

--Nəticələr göstərir ki, istifadəçi aktivliyi mövsümi xarakter daşıyır. 
--Oktyabr ayında rəy sayı (350) və rəy verilən kitabların sayı (83) ən yüksək, iyun ayında isə ən aşağı (5 rəy, 5 kitab) olmuşdur. 
--Bu səbəbdən marketinq kampaniyaları, yeni kitab təqdimatları və endirim aksiyalarının yüksək aktivlik olan aylarda keçirilməsi daha effektiv, 
--aşağı aktivlik dövrlərində isə istifadəçi marağını artırmağa yönəlmiş tədbirlərin həyata keçirilməsi məqsədəuyğundur.



--DATA QUALITY YOXLAMALARI
with total_books as (select count(*) as cnt from books),
     total_reviews as (select count(*) as cnt from reviews),
     total_genres as (select count(*) as cnt from genres),

book_title_checks as (
    select
        round(100-(select count(*) from books where book_title is null)*100.0/cnt,2) as completeness,
        round(100-(select count(*) from (select book_title from books group by book_title having count(*)>1))*100.0/cnt,2) as uniqueness,
        null as validity,
        null as consistency
    from total_books
),
genre_id_checks as (
    select
        round(100-(select count(*) from books where genre_id is null)*100.0/cnt,2) as completeness,
        null as uniqueness,
        null as validity,
        round(100-(select count(*) from books where genre_id not in (select genre_id from genres))*100.0/cnt,2) as consistency
    from total_books
),
book_id_checks as (
    select
        round(100-(select count(*) from reviews where book_id is null)*100.0/cnt,2) as completeness,
        null as uniqueness,
        null as validity,
        round(100-(select count(*) from reviews where book_id not in (select book_id from books))*100.0/cnt,2) as consistency
    from total_reviews
),
reviewer_rating_checks as (
    select
        round(100-(select count(*) from reviews where reviewer_rating is null)*100.0/cnt,2) as completeness,
        null as uniqueness,
        round(100-(select count(*) from reviews where reviewer_rating not between 1 and 5)*100.0/cnt,2) as validity,
        null as consistency
    from total_reviews
),
review_date_checks as (
    select
        round(100-(select count(*) from reviews where review_date is null)*100.0/cnt,2) as completeness,
        null as uniqueness,
        round(100-(select count(*) from reviews where review_date>sysdate)*100.0/cnt,2) as validity,
        null as consistency
    from total_reviews
),
genre_name_checks as (
    select
        round(100-(select count(*) from genres where genre_name is null)*100.0/cnt,2) as completeness,
        round(100-(select count(*) from (select genre_name from genres group by genre_name having count(*)>1))*100.0/cnt,2) as uniqueness,
        null as validity,
        null as consistency
    from total_genres
),
all_checks as (
    select 'book_title' as column_name,completeness,uniqueness,validity,consistency from book_title_checks
    union all
    select 'genre_id' as column_name,completeness,uniqueness,validity,consistency from genre_id_checks
    union all
    select 'book_id' as column_name,completeness,uniqueness,validity,consistency from book_id_checks
    union all
    select 'reviewer_rating' as column_name,completeness,uniqueness,validity,consistency from reviewer_rating_checks
    union all
    select 'review_date' as column_name,completeness,uniqueness,validity,consistency from review_date_checks
    union all
    select 'genre_name' as column_name,completeness,uniqueness,validity,consistency from genre_name_checks
)
select
    column_name,
    case when completeness is not null then to_char(completeness) else '-' end as completeness,
    case when uniqueness is not null then to_char(uniqueness) else '-' end as uniqueness,
    case when validity is not null then to_char(validity) else '-' end as validity,
    case when consistency is not null then to_char(consistency) else '-' end as consistency,
    round((nvl(completeness,0)+nvl(uniqueness,0)+nvl(validity,0)+nvl(consistency,0))/nullif((case when completeness is not null then 1 else 0 end)+(case when uniqueness is not null then 1 else 0 end)+(case when validity is not null then 1 else 0 end)+(case when consistency is not null then 1 else 0 end),0),2) as dq_score
from all_checks
order by column_name;