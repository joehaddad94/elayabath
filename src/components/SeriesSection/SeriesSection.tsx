import Image from "next/image";
import Link from "next/link";
import { Container, Section } from "@/components/Container/Container";
import { format, type Dictionary } from "@/lib/i18n";
import type { Locale } from "@/lib/i18n/config";
import { routes } from "@/lib/routes";
import type { CollectionSeries } from "@/lib/types";
import styles from "./SeriesSection.module.css";

/**
 * "Complete the FLUX look": the rest of a collection's series, one group per
 * collection (FLUX in Showers, FLUX in Accessories), a few products each.
 *
 * A suggestion, not more catalogue: a large heading so it reads as its own
 * section, and light cards (photo, type, item code) that each open the
 * product, with no buttons. A group showing only some of its products links
 * to all of them.
 */
export function SeriesSection({ series, locale, t }: { series: CollectionSeries; locale: Locale; t: Dictionary }) {
  return (
    <Section tight>
      <Container>
        <div className={styles.head}>
          <h2>{format(t.collection.seriesHeading, { series: series.name })}</h2>
          {t.collection.seriesNote && <p>{t.collection.seriesNote}</p>}
        </div>
        {series.groups.map((group) => {
          const href = routes.collection(group.categorySlug, group.slug, locale);
          const more = group.count > group.products.length;
          return (
            <section key={`${group.categorySlug}/${group.slug}`} className={styles.group}>
              <div className={styles.groupHead}>
                <h3>{group.categoryName}</h3>
                <Link href={href}>
                  {more ? format(t.collection.seriesViewAll, { n: group.count }) : t.collection.view}
                  <span className="sr-only">: {group.name} {group.categoryName}</span>
                  <span aria-hidden="true">→</span>
                </Link>
              </div>
              <ul className={styles.grid}>
                {group.products.map((product) => (
                  <li key={product.slug}>
                    <Link className={styles.card} href={routes.product(product.slug, locale)}>
                      {product.image ? (
                        <Image
                          src={product.image.src}
                          alt={product.image.alt}
                          width={product.image.width}
                          height={product.image.height}
                          sizes="(max-width: 48rem) 50vw, (max-width: 72rem) 25vw, 16rem"
                        />
                      ) : (
                        <span className={styles.noPhoto}>{t.common.noPhoto}</span>
                      )}
                      <span className={styles.meta}>
                        {product.type && <span className={styles.type}>{product.type}</span>}
                        <span className={styles.sku}>{product.sku}</span>
                      </span>
                    </Link>
                  </li>
                ))}
              </ul>
            </section>
          );
        })}
      </Container>
    </Section>
  );
}
