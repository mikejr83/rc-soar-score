import { pageMetadata } from '@/lib/page-metadata';
import { Metadata } from 'next/dist/lib/metadata/types/metadata-interface';

import { Callout } from '@/components/docs/bits';
import { Figure } from '@/components/docs/figure';
import { Figures } from '@/components/docs/figures';

export const metadata: Metadata = pageMetadata('Participants');

export default function ParticipantsPage() {
  return (
    <>
      <p className="eyebrow">
        <b>Director</b> · Reference
      </p>
      <h1>Participants</h1>
      <p className="lede">
        The participants page allows you to manage and review contest participants.
      </p>
    </>
  );
}
