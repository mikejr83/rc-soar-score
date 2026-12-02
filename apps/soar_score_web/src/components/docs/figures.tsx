"use client";

import { useState } from "react";
import Lightbox from "yet-another-react-lightbox";
import captions from "yet-another-react-lightbox/plugins/captions";
import counter from "yet-another-react-lightbox/plugins/counter";

import "yet-another-react-lightbox/styles.css";
import "yet-another-react-lightbox/plugins/captions.css";
import "yet-another-react-lightbox/plugins/counter.css";

import styles from "./docs.module.css";

export type FigureItem = {
  /** Path relative to `public/images/`. */
  src: string;
  alt: string;
  caption?: string;
};

/** A group of screenshots as 96px thumbnails sharing one YARL lightbox. */
export function Figures({
  figures,
  caption,
}: {
  figures: FigureItem[];
  caption?: string;
}) {
  const [openIndex, setOpenIndex] = useState<number | null>(null);
  const items = figures.map((figure) => ({
    url: `/images/${figure.src}`,
    alt: figure.alt,
    caption: figure.caption,
  }));
  return (
    <figure
      className={styles.figure + " " + styles.figureSolid + " " + styles.figures}
    >
      <div className={styles.thumbs}>
        {items.map((item, i) => (
          <button
            type="button"
            key={item.url}
            className={styles.thumbBtn}
            onClick={() => setOpenIndex(i)}
          >
            <img className={styles.thumb} src={item.url} alt={item.alt} loading="lazy" />
          </button>
        ))}
      </div>
      {caption && <figcaption>{caption}</figcaption>}
      <Lightbox
        open={openIndex !== null}
        index={openIndex ?? 0}
        close={() => setOpenIndex(null)}
        controller={{ closeOnBackdropClick: true }}
        slides={items.map((item) => ({
          src: item.url,
          alt: item.alt,
          description: item.caption,
        }))}
        plugins={[captions, counter]}
      />
    </figure>
  );
}
