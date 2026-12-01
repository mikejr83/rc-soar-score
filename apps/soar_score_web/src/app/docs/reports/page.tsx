import { pageMetadata } from '@/lib/page-metadata';
import { Metadata } from 'next/dist/lib/metadata/types/metadata-interface';

import { Callout } from '@/components/docs/bits';
import { Figure } from '@/components/docs/figure';
import { Figures } from '@/components/docs/figures';

export const metadata: Metadata = pageMetadata('Reports');

export default function ReportsPage() {
  return (
    <>
      <p className="eyebrow">
        <b>Director</b> · Reference
      </p>
      <h1>Reports</h1>
      <p className="lede">
        The reports page allows you to generate and review various contest
        reports.
      </p>
    </>
  );
}
