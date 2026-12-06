

## 20.1 : BOTH RETURN THE SAME NUMBER OF ROWS
THE Developer A -> RETURN 419_597 ROWS
THE Developer B -> RETURN 419_597 ROWS


## 20.2: 
## Developer A — Execution Plan Analysis

### Query approach

Developer A uses an `INNER JOIN` between `StudentProfiles` and `Enrollments`, then applies `DISTINCT` to remove duplicate students.

A student with multiple enrollments may initially produce multiple rows after the JOIN. `DISTINCT` ensures that each student appears only once in the final result.

### Execution Plan Operators

The execution plan is read from right to left.

| Operator | Type / Role | What it does |
|---|---|---|
| Index Scan (NonClustered) — Enrollments | Physical | Reads the required entries from the nonclustered index on `Enrollments`. |
| Stream Aggregate | Physical — Aggregate | Groups consecutive rows with the same grouping key, helping reduce duplicate enrollment-related rows. |
| Parallelism (Repartition Streams) | Physical | Redistributes rows between parallel workers so the next operation can process the data. |
| Hash Match (Aggregate) | Physical — Aggregate | Uses a hash table to perform aggregation and combine duplicate grouping keys across the input streams. |
| Index Scan (NonClustered) — StudentProfiles | Physical | Reads student data from a nonclustered index. |
| Parallelism (Repartition Streams) | Physical | Redistributes student rows between parallel workers. |
| Hash Match (Inner Join) | Physical implementation of Inner Join | Matches students with their enrollments using `StudentProfiles.Id = Enrollments.StudentId`. |
| Bitmap Create | Physical optimization | Creates a bitmap filter to help eliminate rows that are unlikely to match during the join. |
| Sort | Physical | Sorts the resulting rows by `StudentNumber`, then `Id`, as requested by the `ORDER BY` clause. |
| Parallelism (Gather Streams) | Physical | Collects rows from parallel workers into the final output stream. |
| SELECT | Logical operation | Returns the final result. |

### Duplicate Enrollments

Developer A removes duplicate students using `DISTINCT`.

The execution plan contains aggregation operators (`Stream Aggregate` and `Hash Match (Aggregate)`) that perform grouping and help eliminate duplicate keys.

The exact grouping keys should be confirmed from the `Group By` properties of these operators.

### Index Access

- `Enrollments`: Nonclustered Index Scan.
- `StudentProfiles`: Nonclustered Index Scan.
- The plan uses scans rather than Index Seeks because it needs to process a large portion of the available data.

### Sorting

A `Sort` operator appears near the end of the execution plan to satisfy:

`ORDER BY StudentNumber, Id`

### Parallelism

The plan uses parallel execution. `Repartition Streams` distributes rows between workers, while `Gather Streams` collects their results.

### Initial Observation

The most expensive estimated operator in the displayed plan is the Nonclustered Index Scan on `Enrollments`, with approximately 67% of the estimated plan cost.

This percentage is an optimizer estimate, not proof that the operator consumed 67% of the actual execution time.

**Note:** Actual performance measurements using `SET STATISTICS IO ON` and `SET STATISTICS TIME ON` are still required before deciding whether Developer A or Developer B is faster.

## Developer B : THE SAME ECECUTION PLAN ANALYSIS IN Developer A


## 20.4
REMOVE DUPLICATE STUDENTS USING DISTINCT IN Developer A's query,IN THE ACTUAL EXECUTION PLAN, THE DISTINCT IS IMPLEMENTED USING
(AGGREGATE OPERATORS, HASH MATCH (AGGREGATE)

IN Developer B's query USE THE EXIST IS THE SEMI JOIN CONTAIN AT LEAST ONE MATCH IN THE OTHER TABLE , BUT THE ACTUAL PALN
USE THE SAME OPERATOR IN THE Developer A's query.

### 20.5 — Index Access, Sorting, and Aggregation

Both Developer A and Developer B have very similar execution plans.

- **Index Seek:** Not present in either execution plan.
- **Index Scan:** Present on `delivery.Enrollments` and `identity.StudentProfiles`. Both operations use Nonclustered Indexes.
- **Table Scan:** Not present in either execution plan.
- **Sort:** Present after the join to satisfy `ORDER BY StudentNumber, Id`.
- **Aggregate:** Both `Stream Aggregate` and `Hash Match (Aggregate)` operators appear in the plans to perform grouping and eliminate duplicate keys.

The two queries use similar index access, sorting, and aggregation operations.

### 20.6

 Developer A => Table 'Enrollments'. Scan count 13, logical reads 18541, physical reads 0 ,
                Table 'StudentProfiles'. Scan count 13, logical reads 2343, physical reads 0
                CPU time = 2909 ms,  elapsed time = 2308 ms.


Developer B => Table 'Enrollments'. Scan count 13, logical reads 18541, physical reads 0
               Table 'StudentProfiles'. Scan count 13, logical reads 2343, physical reads 0,
                 CPU time = 2612 ms,  elapsed time = 2398 ms.


### 20.7 — Repeated Execution and Average Elapsed Time

Both queries were warmed up before collecting measurements to reduce the impact of initial execution and data caching.

Each query was then executed five times under the same conditions. The execution order was alternated between rounds to reduce the effect of always running one query first.

| Run | Developer A Elapsed Time (ms) | Developer B Elapsed Time (ms) |
|---|---:|---:|
| 1 | 2719  |2627 |
| 2 | 3042| 2992 |
| 3 | 2943 | 3042 |
| 4 | 2286 | 2429 |
| 5 |2422| 2409 |
| **Average** | **2,682** | **2,699** |

**Result:** Developer A  had the lower average elapsed time in this test.

The measurements represent the observed performance under the tested environment and workload.



### 20.8

**Performance Comparison and Conclusion**

Both queries showed very similar execution times and execution plans under the tested conditions. The measured performance difference was small and did not demonstrate a clear or significant advantage for either query.

Therefore, neither `JOIN + DISTINCT` nor `EXISTS` can be considered noticeably faster based on this experiment. The SQL Server Optimizer produced similar execution strategies for both queries.

Performance may change with larger data volumes, different data distributions, or changes in indexes and statistics.