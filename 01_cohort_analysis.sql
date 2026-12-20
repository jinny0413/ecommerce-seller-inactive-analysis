/* - 분석 대상: Olist E-commerce 데이터
   - 작성자: 신현진 */

USE olist_ecommerce;


# 1. 코호트별 활성 셀러율 
-- 코호트 기준 : 첫 매출 후 다음 매출까지의 월 간격 (실제 날짜 간격 기준)  
SELECT cohort_size,
MAX(CASE WHEN period = 0 THEN pct_retained END) AS month0,
MAX(CASE WHEN period = 1 THEN pct_retained END) AS month1,
MAX(CASE WHEN period = 2 THEN pct_retained END) AS month2,
MAX(CASE WHEN period = 3 THEN pct_retained END) AS month3,
MAX(CASE WHEN period = 4 THEN pct_retained END) AS month4,
MAX(CASE WHEN period = 5 THEN pct_retained END) AS month5,
MAX(CASE WHEN period = 6 THEN pct_retained END) AS month6,
MAX(CASE WHEN period = 7 THEN pct_retained END) AS month7,
MAX(CASE WHEN period = 8 THEN pct_retained END) AS month8,
MAX(CASE WHEN period = 9 THEN pct_retained END) AS month9,
MAX(CASE WHEN period = 10 THEN pct_retained END) AS month10,
MAX(CASE WHEN period = 11 THEN pct_retained END) AS month11,
MAX(CASE WHEN period = 12 THEN pct_retained END) AS month12
FROM ( 
SELECT 
	period, 
	FIRST_VALUE(cohort_retained) OVER(ORDER BY period) AS cohort_size,
	cohort_retained,
	ROUND(cohort_retained * 1.0 / FIRST_VALUE(cohort_retained) OVER(ORDER BY period), 2) AS pct_retained
FROM ( 
SELECT 
	TIMESTAMPDIFF(MONTH, F.min_purchased, X.purchased) AS period, 
    COUNT(DISTINCT F.seller_id) AS cohort_retained
FROM (
    SELECT
        B.seller_id,
        MIN(DATE_FORMAT(D.order_purchase_timestamp, '%Y-%m-%d')) AS min_purchased
    FROM olist_ecommerce.olist_orders_dataset D 
    JOIN olist_ecommerce.olist_order_items_dataset B 
    ON D.order_id = B.order_id 
	GROUP BY 1
) AS F
JOIN (
    SELECT 
		I.seller_id, 
        DATE_FORMAT(J.order_purchase_timestamp, '%Y-%m-%d') AS purchased
     FROM olist_ecommerce.olist_orders_dataset J 
    JOIN olist_ecommerce.olist_order_items_dataset I 
    ON J.order_id = I.order_id) AS X 
ON F.seller_id = X.seller_id
GROUP BY 1 ) AS AA 
GROUP BY 1 ) AS BB
GROUP BY 1;


# 2. 코호트별 매출액 유지율
-- 코호트 기준 : 첫 매출 후 다음 매출까지의 월 간격 (실제 날짜 간격 기준)  
SELECT cohort_revenue,
MAX(CASE WHEN period = 0 THEN pct_priced END) AS month0,
MAX(CASE WHEN period = 1 THEN pct_priced END) AS month1,
MAX(CASE WHEN period = 2 THEN pct_priced END) AS month2,
MAX(CASE WHEN period = 3 THEN pct_priced END) AS month3,
MAX(CASE WHEN period = 4 THEN pct_priced END) AS month4,
MAX(CASE WHEN period = 5 THEN pct_priced END) AS month5,
MAX(CASE WHEN period = 6 THEN pct_priced END) AS month6,
MAX(CASE WHEN period = 7 THEN pct_priced END) AS month7,
MAX(CASE WHEN period = 8 THEN pct_priced END) AS month8,
MAX(CASE WHEN period = 9 THEN pct_priced END) AS month9,
MAX(CASE WHEN period = 10 THEN pct_priced END) AS month10,
MAX(CASE WHEN period = 11 THEN pct_priced END) AS month11,
MAX(CASE WHEN period = 12 THEN pct_priced END) AS month12
FROM ( 
SELECT 
	period,
	FIRST_VALUE(cohort_priced) OVER(ORDER BY period) AS cohort_revenue,
	cohort_priced,
	ROUND(cohort_priced * 1.0 / FIRST_VALUE(cohort_priced) OVER(ORDER BY period), 2) AS pct_priced
FROM ( 
SELECT 
	TIMESTAMPDIFF(MONTH, F.min_purchased, X.purchased) AS period, 
    SUM(X.price) AS cohort_priced
FROM (
    SELECT
        B.seller_id,
        MIN(DATE_FORMAT(D.order_purchase_timestamp, '%Y-%m-%d')) AS min_purchased
    FROM olist_ecommerce.olist_orders_dataset D 
    JOIN olist_ecommerce.olist_order_items_dataset B 
    ON D.order_id = B.order_id 
	GROUP BY 1
) AS F
JOIN (
    SELECT 
		I.seller_id, 
        DATE_FORMAT(J.order_purchase_timestamp, '%Y-%m-%d') AS purchased,
		SUM(I.price) AS price
     FROM olist_ecommerce.olist_orders_dataset J 
    JOIN olist_ecommerce.olist_order_items_dataset I 
    ON J.order_id = I.order_id 
	GROUP BY 1, 2 ) AS X 
ON F.seller_id = X.seller_id
GROUP BY 1 ) AS AA 
GROUP BY 1 ) AS BB 
GROUP BY 1; 


# 3. 초기 활성 셀러, 비활성 셀러 라벨링 (초기 확인) 
-- 활성 셀러 기준 : 첫 매출 후 1개월 이내 (period = 1) 다음 매출이 발생한 셀러 
SELECT
	AA.seller_id, 
    CASE WHEN MAX(AA.period = 1) = 1 THEN 'active' 
    ELSE 'inactive' END AS 'is_active'
FROM ( 
SELECT 
	TIMESTAMPDIFF(MONTH, F.min_purchased, X.purchased) AS period, 
    X.seller_id
FROM (
    SELECT
        B.seller_id,
        MIN(DATE_FORMAT(D.order_purchase_timestamp, '%Y-%m-%d')) AS min_purchased
    FROM olist_ecommerce.olist_orders_dataset D 
    JOIN olist_ecommerce.olist_order_items_dataset B 
    ON D.order_id = B.order_id 
	GROUP BY 1
) AS F
JOIN (
    SELECT 
		I.seller_id, 
        DATE_FORMAT(J.order_purchase_timestamp, '%Y-%m-%d') AS purchased
     FROM olist_ecommerce.olist_orders_dataset J 
    JOIN olist_ecommerce.olist_order_items_dataset I 
    ON J.order_id = I.order_id) AS X 
ON F.seller_id = X.seller_id) AS AA
GROUP BY AA.seller_id; 


# 4. 셀러별 활성 셀러 구분, 고객 만족도, 리뷰 개수, 배송 시간, 예상 배송 시간과의 차이
-- 활성 셀러 기준 : 첫 매출 후 1개월 이내 (period = 1) 다음 매출이 발생한 셀러 
SELECT 
	BB.seller_id,
	BB.is_active, 
    EE.seller_revenue, 
	EE.review_scores, 
    EE.review_counts, 
    EE.delivered_times, 
    EE.estimated_delivered_time_diffs
FROM (
SELECT
	AA.seller_id, 
    CASE WHEN MAX(AA.period = 1) = 1 THEN 'active' 
    ELSE 'inactive' END AS 'is_active'
FROM ( 
SELECT 
	TIMESTAMPDIFF(MONTH, F.min_purchased, X.purchased) AS period, 
    X.seller_id
FROM (
    SELECT
        B.seller_id,
        MIN(DATE_FORMAT(D.order_purchase_timestamp, '%Y-%m-%d')) AS min_purchased
    FROM olist_ecommerce.olist_orders_dataset D 
    JOIN olist_ecommerce.olist_order_items_dataset B 
    ON D.order_id = B.order_id 
	GROUP BY 1
) AS F
JOIN (
    SELECT 
		I.seller_id, 
        DATE_FORMAT(J.order_purchase_timestamp, '%Y-%m-%d') AS purchased
     FROM olist_ecommerce.olist_orders_dataset J 
    JOIN olist_ecommerce.olist_order_items_dataset I 
    ON J.order_id = I.order_id) AS X 
ON F.seller_id = X.seller_id) AS AA
GROUP BY AA.seller_id ) AS BB 
LEFT JOIN (
	SELECT 
		CC.seller_id,
        SUM(CC.price) AS 'seller_revenue', 
        AVG(DD.review_score) AS 'review_scores', 
		COUNT(DD.review_comment_message) AS 'review_counts', 
        AVG(FF.delivered_time) AS 'delivered_times', 
        AVG(FF.estimated_delivered_time_diff) AS 'estimated_delivered_time_diffs' 
    FROM olist_order_items_dataset AS CC 
    LEFT JOIN olist_order_reviews_dataset AS DD
    ON CC.order_id = DD.order_id
    LEFT JOIN (
		SELECT 
			order_id, 
			TIMESTAMPDIFF(SECOND, order_purchase_timestamp, order_delivered_customer_date) AS delivered_time, 
            TIMESTAMPDIFF(SECOND, order_estimated_delivery_date, order_delivered_customer_date) AS estimated_delivered_time_diff 
        FROM olist_orders_dataset ) AS FF 
    ON CC.order_id = FF.order_id
    GROUP BY CC.seller_id ) AS EE 
ON BB.seller_id = EE.seller_id; 


# 5. 활성 셀러 여부 별 매출, 고객 만족도, 리뷰 개수, 배송 시간, 예상 배송 시간과의 차이 
-- 활성 셀러 기준 : 첫 매출 후 1개월 이내 (period = 1) 다음 매출이 발생한 셀러 
SELECT 
	is_active, 
	AVG(seller_revenue), 
    AVG(review_scores), 
    AVG(review_counts),
    AVG(delivered_times), 
    AVG(estimated_delivered_time_diffs) 
FROM (
SELECT 
	BB.seller_id,
	BB.is_active, 
    EE.seller_revenue, 
	EE.review_scores, 
    EE.review_counts, 
    EE.delivered_times, 
    EE.estimated_delivered_time_diffs
FROM (
SELECT
	AA.seller_id, 
    CASE WHEN MAX(AA.period = 1) = 1 THEN 'active' 
    ELSE 'inactive' END AS 'is_active'
FROM ( 
SELECT 
	TIMESTAMPDIFF(MONTH, F.min_purchased, X.purchased) AS period, 
    X.seller_id
FROM (
    SELECT
        B.seller_id,
        MIN(DATE_FORMAT(D.order_purchase_timestamp, '%Y-%m-%d')) AS min_purchased
    FROM olist_ecommerce.olist_orders_dataset D 
    JOIN olist_ecommerce.olist_order_items_dataset B 
    ON D.order_id = B.order_id 
	GROUP BY 1
) AS F
JOIN (
    SELECT 
		I.seller_id, 
        DATE_FORMAT(J.order_purchase_timestamp, '%Y-%m-%d') AS purchased
     FROM olist_ecommerce.olist_orders_dataset J 
    JOIN olist_ecommerce.olist_order_items_dataset I 
    ON J.order_id = I.order_id) AS X 
ON F.seller_id = X.seller_id) AS AA
GROUP BY AA.seller_id ) AS BB 
LEFT JOIN (
	SELECT 
		CC.seller_id,
        SUM(CC.price) AS 'seller_revenue', 
        AVG(DD.review_score) AS 'review_scores', 
		COUNT(DD.review_comment_message) AS 'review_counts', 
        AVG(FF.delivered_time) AS 'delivered_times', 
        AVG(FF.estimated_delivered_time_diff) AS 'estimated_delivered_time_diffs' 
    FROM olist_order_items_dataset AS CC 
    LEFT JOIN olist_order_reviews_dataset AS DD
    ON CC.order_id = DD.order_id
    LEFT JOIN (
		SELECT 
			order_id, 
			TIMESTAMPDIFF(SECOND, order_purchase_timestamp, order_delivered_customer_date) AS delivered_time, 
            TIMESTAMPDIFF(SECOND, order_estimated_delivery_date, order_delivered_customer_date) AS estimated_delivered_time_diff 
        FROM olist_orders_dataset ) AS FF 
    ON CC.order_id = FF.order_id
    GROUP BY CC.seller_id ) AS EE 
ON BB.seller_id = EE.seller_id ) AS GG
GROUP BY is_active; 


# 6. 활성 셀러 여부 별 매출, 고객 만족도, 리뷰 개수, 배송 시간, 예상 배송 시간과의 차이 (단위 변환)
-- 활성 셀러 기준 : 첫 매출 후 1개월 이내 (period = 1) 다음 매출이 발생한 셀러 
-- 1R$ (헤알) 을 250 KRW 로 환산
SELECT 
	is_active, 
	ROUND(AVG(seller_revenue * 250), 0), 
    ROUND(AVG(review_scores), 2), 
    ROUND(AVG(review_counts), 0),
    ROUND(AVG(delivered_times / 86400), 2), 
    ROUND(AVG(estimated_delivered_time_diffs / 86400), 2)
FROM (
SELECT 
	BB.seller_id,
	BB.is_active, 
    EE.seller_revenue, 
	EE.review_scores, 
    EE.review_counts, 
    EE.delivered_times, 
    EE.estimated_delivered_time_diffs
FROM (
SELECT
	AA.seller_id, 
    CASE WHEN MAX(AA.period = 1) = 1 THEN 'active' 
    ELSE 'inactive' END AS 'is_active'
FROM ( 
SELECT 
	TIMESTAMPDIFF(MONTH, F.min_purchased, X.purchased) AS period, 
    X.seller_id
FROM (
    SELECT
        B.seller_id,
        MIN(DATE_FORMAT(D.order_purchase_timestamp, '%Y-%m-%d')) AS min_purchased
    FROM olist_ecommerce.olist_orders_dataset D 
    JOIN olist_ecommerce.olist_order_items_dataset B 
    ON D.order_id = B.order_id 
	GROUP BY 1
) AS F
JOIN (
    SELECT 
		I.seller_id, 
        DATE_FORMAT(J.order_purchase_timestamp, '%Y-%m-%d') AS purchased
     FROM olist_ecommerce.olist_orders_dataset J 
    JOIN olist_ecommerce.olist_order_items_dataset I 
    ON J.order_id = I.order_id) AS X 
ON F.seller_id = X.seller_id) AS AA
GROUP BY AA.seller_id ) AS BB 
LEFT JOIN (
	SELECT 
		CC.seller_id,
        SUM(CC.price) AS 'seller_revenue', 
        AVG(DD.review_score) AS 'review_scores', 
		COUNT(DD.review_comment_message) AS 'review_counts', 
        AVG(FF.delivered_time) AS 'delivered_times', 
        AVG(FF.estimated_delivered_time_diff) AS 'estimated_delivered_time_diffs' 
    FROM olist_order_items_dataset AS CC 
    LEFT JOIN olist_order_reviews_dataset AS DD
    ON CC.order_id = DD.order_id
    LEFT JOIN (
		SELECT 
			order_id, 
			TIMESTAMPDIFF(SECOND, order_purchase_timestamp, order_delivered_customer_date) AS delivered_time, 
            TIMESTAMPDIFF(SECOND, order_estimated_delivery_date, order_delivered_customer_date) AS estimated_delivered_time_diff 
        FROM olist_orders_dataset ) AS FF 
    ON CC.order_id = FF.order_id
    GROUP BY CC.seller_id ) AS EE 
ON BB.seller_id = EE.seller_id ) AS GG
GROUP BY is_active; 

