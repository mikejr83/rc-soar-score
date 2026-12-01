import { pageMetadata } from '@/lib/page-metadata';
import { Metadata } from 'next/dist/lib/metadata/types/metadata-interface';

import { Callout } from '@/components/docs/bits';
import { Figure } from '@/components/docs/figure';
import { Figures } from '@/components/docs/figures';

export const metadata: Metadata = pageMetadata('Scoring');

export default function ScoringPage() {
  return (
    <>
      <p className="eyebrow">
        <b>Director</b> · Reference
      </p>
      <h1>Scoring</h1>
      <p className="lede">
        The scoring page allows you to enter and review scores for the contest.
      </p>
    </>
  );
}
