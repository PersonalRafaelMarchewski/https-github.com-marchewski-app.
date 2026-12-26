import Card from "@/components/Card";

type MaybeError = { message: string } | null | undefined;

// Mostra os erros reais de consultas ao Supabase em vez de deixar a página
// cair silenciosamente num "nenhum item" — foi assim que o bug de JWT da
// Supabase (dez/2026) passou batido em Agenda/Finanças/Dietas/Renovações
// por dias: só "Meus alunos" avisava, as outras páginas pareciam vazias.
export default function QueryErrorBanner({ errors }: { errors: MaybeError[] }) {
  const messages = Array.from(new Set(errors.filter((e): e is { message: string } => !!e).map((e) => e.message)));

  if (messages.length === 0) return null;

  return (
    <Card className="mb-4 text-orange">
      Erro ao carregar dados: {messages.join(" · ")}
    </Card>
  );
}
