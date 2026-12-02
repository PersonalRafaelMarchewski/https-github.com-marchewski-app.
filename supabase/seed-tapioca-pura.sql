-- Tapioca pura (goma de tapioca hidratada, cozida, sem manteiga e sem
-- recheio) — pedido do Rafa pra montar uma dieta.
--
-- O que a base já tinha e por que não bastava:
--   551  Tapioca, com manteiga (TACO)  347,83 kcal · P 0,09 · C 63,59 ·
--        G 10,91 · fibra 0 · Na 157,52 — já embute manteiga na gordura e
--        no sódio, não serve pra quem prescreve a goma pura e soma a
--        manteiga (ou não) como item separado.
--   Não existe nenhum outro item "tapioca" na base.
--
-- FONTE PRINCIPAL: TBCA (Tabela Brasileira de Composição de Alimentos,
-- FoRC/USP), código BRC0906B, "Tapioca, sem manteiga, sem recheio":
--   289 kcal · P 0,36 · C 71,9 · fibra 0,2 · G 0 · (sódio não informado
--   na fonte consultada).
--
-- CONFERÊNCIA (2ª fonte, independente): retro-cálculo a partir do próprio
-- item 551 já presente na base (TACO, "Tapioca, com manteiga"). Isolando a
-- fração de manteiga pela gordura (10,91 / ~82 g de gordura da manteiga
-- com sal ≈ 13,3% de manteiga na mistura) e subtraindo a contribuição da
-- manteiga nas calorias e no carboidrato, sobra ≈290 kcal e ≈73 g de
-- carboidrato pra goma pura — bate com o TBCA (289 kcal / 71,9 g) dentro de
-- ~1%, confirmando a fonte principal.
--
-- Um terceiro ponto (FatSecret, entrada genérica "Tapioca", sem marca) deu
-- 347 kcal / 86 g carboidrato / ~0 g gordura — mais alto que TBCA e o
-- retro-cálculo. Não usado: é compatível com goma seca/menos hidratada
-- (mesma faixa da Fécula de mandioca, taco_id 124, 330,85 kcal), não com a
-- goma já hidratada e cozida (que é o que foi pedido). Ficou só como
-- registro de variação entre marcas/estados de hidratação.
--
-- Atwater: 0,36×4 + (71,9-0,2)×4 + 0,2×2 + 0×9 = 288,64 ≈ 289 (fonte) ✓
--
-- Sódio: não informado nem pelo TBCA nem pelo retro-cálculo (que dependeria
-- de a manteiga de referência ser com ou sem sal — não dá pra isolar com
-- segurança). Goma de tapioca pura (fécula + água, sem sal adicionado) fica
-- na faixa de outros derivados de mandioca sem tempero já na base: Fécula
-- de mandioca (124) 2,45 mg, Mandioca crua (130) 2,15 mg, Polvilho doce
-- (146) 1,58 mg. Usado 2,5 mg/100g por analogia a esses itens — é só uma
-- estimativa (campo sodium_per_100g é dormente no app hoje).
--
-- taco_id 90220 (o maior em uso nos seeds era 90219, seed-pure-batata-leite.sql).
-- Insert idempotente.

insert into foods (taco_id, name, category, calories_per_100g, protein_per_100g,
                   carbs_per_100g, fat_per_100g, fiber_per_100g, sodium_per_100g)
values
-- TBCA BRC0906B "Tapioca, sem manteiga, sem recheio"; conferido por
-- retro-cálculo contra o item 551 já existente (ver comentário acima)
(90220, 'Tapioca, sem manteiga, sem recheio', 'Alimentos preparados', 289, 0.36, 71.9, 0, 0.2, 2.5)
on conflict (taco_id) do nothing;
