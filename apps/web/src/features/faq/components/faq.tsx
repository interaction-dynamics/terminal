import { getTranslations } from '@/adapters/translation';
import {
  Accordion,
  AccordionContent,
  AccordionItem,
  AccordionTrigger,
} from '@/components/ui/accordion';
import content from '@/content/json/faq.en.json';

export async function Faq() {
  const { t } = await getTranslations('faq');

  return (
    <section aria-labelledby="faq" className="mx-auto max-w-6xl px-6 py-24 md:py-32">
      <div className="grid gap-12 lg:grid-cols-[1fr_1.6fr]">
        <div>
          <p className="flex items-center gap-2 text-sm text-muted-foreground">
            <span aria-hidden="true" className="size-1.5 rounded-full bg-brand" />
            FAQ
          </p>
          <h2
            id="faq"
            className="text-gradient mt-4 text-4xl font-semibold tracking-[-0.035em] text-balance md:text-5xl"
          >
            {t('title')}
          </h2>
          <p className="mt-5 text-lg text-muted-foreground">{t('description')}</p>
        </div>
        <Accordion type="single" collapsible className="w-full border-t border-border">
          {content.faq.map((item) => (
            <AccordionItem value={item.question} key={item.question} className="border-border">
              <AccordionTrigger className="py-5 text-base font-medium text-foreground hover:no-underline [&>svg]:text-muted-foreground">
                {item.question}
              </AccordionTrigger>
              <AccordionContent className="pb-5 text-[15px] leading-relaxed text-muted-foreground">
                {item.answer}
              </AccordionContent>
            </AccordionItem>
          ))}
        </Accordion>
      </div>
    </section>
  );
}
