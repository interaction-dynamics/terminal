import { Faq } from '@/features/faq';
import { Pricing } from '@/features/pricing';
import { Closing } from './_components/closing';
import { Features } from './_components/features';
import { Hero } from './_components/hero';
import { Philosophy } from './_components/philosophy';
import { Statement } from './_components/statement';

/** The whole website on one page (specs/002-one-page-website). */
export default function Index() {
  return (
    <main id="main">
      <Hero />
      <Statement />
      <Features />
      <Philosophy />
      <Pricing />
      <Faq />
      <Closing />
    </main>
  );
}
