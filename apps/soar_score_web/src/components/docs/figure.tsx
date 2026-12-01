"use client";

import { useState } from "react";
import Lightbox from "yet-another-react-lightbox";
import captions from "yet-another-react-lightbox/plugins/captions";

import "yet-another-react-lightbox/styles.css";
import "yet-another-react-lightbox/plugins/captions.css";

import styles from "./docs.module.css";

/** A constrained inline screenshot that opens in a YARL lightbox on click. */
export function Figure({
  src,
  alt,
  caption,
  wide = false,
}: {
  /** Path relative to `public/images/`. */
  src: string;
  alt: string;
  caption?: string;
  wide?: boolean;
}) {
  const [open, setOpen] = useState(false);
  const url = `/images/${src}`;
  return (
    <figure
      className={
        styles.figure + " " + styles.figureSolid + (wide ? " " + styles["figure--wide"] : "")
      }
    >
      <button
        type="button"
        className={styles.figureBtn}
        onClick={() => setOpen(true)}
      >
        <img className={styles.figureImg} src={url} alt={alt} loading="lazy" />
      </button>
      {caption && <figcaption>{caption}</figcaption>}
      <Lightbox
        open={open}
        close={() => setOpen(false)}
        slides={[{ src: url, alt, description: caption }]}
        plugins={[captions]}
      />
    </figure>
  );
}
