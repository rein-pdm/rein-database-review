# rein-database-review

A [Rein](https://rein-lang.com) program. It reviews the database work of one pull request: migrations, schema changes, data backfills and queries. An unsafe migration is a Critical finding that blocks the merge. It never changes code and never posts.

```sh
rein install -g github:tupe12334/rein-database-review#v0.1.0
```

```rein
import { main as databaseReview } from "database-review";
import { Result } from "database-review/result.struct";

const database: Result = await databaseReview(pr=pr);
```

It answers `blocking`, `critical` and `others`, the same shape as `error-monitoring-review`. `review-handler` calls it. Run `./test.sh` and `rein check .` before a change.

## License

[PolyForm Shield 1.0.0](LICENSE).
