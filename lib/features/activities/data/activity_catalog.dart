class ActivityQuestion {
  const ActivityQuestion({
    required this.prompt,
    required this.options,
    required this.answerIndex,
    required this.formula,
    required this.explanation,
  });

  final String prompt;
  final List<String> options;
  final int answerIndex;
  final String formula;
  final String explanation;
}

class ActivitySet {
  const ActivitySet({
    required this.subjectName,
    required this.summary,
    required this.keyIdea,
    required this.questions,
  });

  final String subjectName;
  final String summary;
  final String keyIdea;
  final List<ActivityQuestion> questions;
}

const activityCatalog = <ActivitySet>[
  ActivitySet(
    subjectName: 'Cinemática',
    summary: 'Descreva movimentos usando posição, tempo e velocidade.',
    keyIdea: 'Escolha o referencial e acompanhe como a posição muda no tempo.',
    questions: [
      ActivityQuestion(
        prompt:
            'Um ciclista percorre 120 m em 20 s. Qual é a velocidade média?',
        options: ['4 m/s', '6 m/s', '12 m/s', '24 m/s'],
        answerIndex: 1,
        formula: 'vₘ = Δs ÷ Δt',
        explanation:
            'Divida o deslocamento pelo intervalo de tempo: 120 m ÷ 20 s = 6 m/s. A unidade m/s indica quantos metros são percorridos a cada segundo.',
      ),
      ActivityQuestion(
        prompt:
            'Um móvel parte a 2 m/s e acelera a 3 m/s² durante 4 s. Qual é a velocidade final?',
        options: ['9 m/s', '12 m/s', '14 m/s', '20 m/s'],
        answerIndex: 2,
        formula: 'v = v₀ + a · t',
        explanation:
            'Substituindo os dados: v = 2 + 3 · 4 = 14 m/s. A aceleração acrescenta 3 m/s à velocidade a cada segundo.',
      ),
      ActivityQuestion(
        prompt:
            'Um corredor percorre 150 m em 30 s. Qual é sua velocidade média?',
        options: ['3 m/s', '5 m/s', '30 m/s', '180 m/s'],
        answerIndex: 1,
        formula: 'vₘ = Δs ÷ Δt',
        explanation:
            'A velocidade média é o deslocamento dividido pelo tempo: 150 ÷ 30 = 5 m/s.',
      ),
      ActivityQuestion(
        prompt:
            'Um móvel parte da posição 10 m e segue a 3 m/s. Onde estará após 5 s?',
        options: ['15 m', '18 m', '25 m', '30 m'],
        answerIndex: 2,
        formula: 's = s₀ + v · t',
        explanation: 'No movimento uniforme, s = 10 + 3 · 5 = 25 m.',
      ),
      ActivityQuestion(
        prompt:
            'Um carro reduz sua velocidade de 20 m/s a 0 m/s em 4 s. Qual é a aceleração média?',
        options: ['5 m/s²', '−5 m/s²', '−4 m/s²', '−20 m/s²'],
        answerIndex: 1,
        formula: 'aₘ = Δv ÷ Δt',
        explanation:
            'A variação da velocidade é 0 − 20 = −20 m/s. Dividindo por 4 s, a aceleração é −5 m/s².',
      ),
    ],
  ),
  ActivitySet(
    subjectName: 'Dinâmica',
    summary: 'Relacione forças, massa e mudanças no movimento.',
    keyIdea: 'A força resultante determina a aceleração do corpo.',
    questions: [
      ActivityQuestion(
        prompt: 'Que força resultante acelera uma massa de 4 kg a 2 m/s²?',
        options: ['2 N', '6 N', '8 N', '16 N'],
        answerIndex: 2,
        formula: 'Fᵣ = m · a',
        explanation:
            'Pela segunda lei de Newton, Fᵣ = 4 kg · 2 m/s² = 8 N. A unidade newton equivale a kg·m/s².',
      ),
      ActivityQuestion(
        prompt:
            'Duas forças horizontais, 10 N para cada lado, atuam no mesmo corpo. Qual é a aceleração resultante?',
        options: ['0 m/s²', '1 m/s²', '10 m/s²', '20 m/s²'],
        answerIndex: 0,
        formula: 'Fᵣ = ΣF',
        explanation:
            'As forças têm sentidos opostos e mesmo módulo, então se anulam: Fᵣ = 10 − 10 = 0 N. Sem força resultante, a aceleração é nula.',
      ),
      ActivityQuestion(
        prompt:
            'Uma força resultante de 10 N atua sobre um corpo de 5 kg. Qual é sua aceleração?',
        options: ['0,5 m/s²', '2 m/s²', '5 m/s²', '50 m/s²'],
        answerIndex: 1,
        formula: 'a = Fᵣ ÷ m',
        explanation: 'Pela segunda lei de Newton, a = 10 ÷ 5 = 2 m/s².',
      ),
      ActivityQuestion(
        prompt: 'O que expressa o princípio da inércia?',
        options: [
          'Todo corpo parado começa a acelerar sozinho.',
          'Um corpo mantém seu estado de movimento se a força resultante for zero.',
          'A força sempre aumenta a massa.',
          'A velocidade depende apenas do peso.',
        ],
        answerIndex: 1,
        formula: 'ΣF = 0 → velocidade constante',
        explanation:
            'Sem força resultante, um corpo permanece em repouso ou continua em movimento retilíneo uniforme.',
      ),
      ActivityQuestion(
        prompt:
            'Uma força de 20 N desloca uma caixa por 3 m na mesma direção. Qual trabalho é realizado?',
        options: ['6 J', '17 J', '23 J', '60 J'],
        answerIndex: 3,
        formula: 'W = F · d',
        explanation:
            'Como força e deslocamento têm a mesma direção, W = 20 · 3 = 60 J.',
      ),
    ],
  ),
  ActivitySet(
    subjectName: 'Eletrodinâmica',
    summary: 'Investigue corrente, tensão e resistência em circuitos.',
    keyIdea: 'A lei de Ohm conecta tensão, corrente e resistência.',
    questions: [
      ActivityQuestion(
        prompt:
            'Uma resistência de 6 Ω está ligada a 18 V. Qual corrente passa por ela?',
        options: ['2 A', '3 A', '6 A', '108 A'],
        answerIndex: 1,
        formula: 'I = V ÷ R',
        explanation:
            'Pela lei de Ohm, I = 18 V ÷ 6 Ω = 3 A. A corrente aumenta com a tensão e diminui quando a resistência cresce.',
      ),
      ActivityQuestion(
        prompt:
            'Dois resistores de 3 Ω e 5 Ω são ligados em série. Qual é a resistência equivalente?',
        options: ['1,9 Ω', '2 Ω', '8 Ω', '15 Ω'],
        answerIndex: 2,
        formula: 'Rₑq = R₁ + R₂ (série)',
        explanation:
            'Em série, as resistências se somam: Rₑq = 3 Ω + 5 Ω = 8 Ω.',
      ),
      ActivityQuestion(
        prompt:
            'Dois resistores de 6 Ω e 3 Ω são ligados em paralelo. Qual é a resistência equivalente?',
        options: ['2 Ω', '3 Ω', '9 Ω', '18 Ω'],
        answerIndex: 0,
        formula: '1/Rₑq = 1/R₁ + 1/R₂',
        explanation:
            'Em paralelo, 1/Rₑq = 1/6 + 1/3 = 1/2. Portanto, Rₑq = 2 Ω.',
      ),
      ActivityQuestion(
        prompt:
            'Um aparelho funciona com 12 V e corrente de 2 A. Qual é sua potência elétrica?',
        options: ['6 W', '10 W', '24 W', '48 W'],
        answerIndex: 2,
        formula: 'P = V · I',
        explanation:
            'A potência é o produto da tensão pela corrente: P = 12 · 2 = 24 W.',
      ),
      ActivityQuestion(
        prompt:
            'Qual corrente percorre um resistor de 10 Ω ligado a uma tensão de 20 V?',
        options: ['0,5 A', '2 A', '10 A', '200 A'],
        answerIndex: 1,
        formula: 'I = V ÷ R',
        explanation: 'Pela lei de Ohm, I = 20 ÷ 10 = 2 A.',
      ),
    ],
  ),
  ActivitySet(
    subjectName: 'Eletromagnetismo',
    summary: 'Explore campos magnéticos e indução eletromagnética.',
    keyIdea: 'Variações do fluxo magnético podem induzir uma tensão elétrica.',
    questions: [
      ActivityQuestion(
        prompt: 'O que pode induzir uma corrente elétrica em uma espira?',
        options: [
          'Manter o ímã parado perto da espira.',
          'Variar o fluxo magnético que atravessa a espira.',
          'Aumentar a massa da espira.',
          'Resfriar o fio sem alterar o campo.',
        ],
        answerIndex: 1,
        formula: 'Lei de Faraday: ε ∝ −ΔΦ/Δt',
        explanation:
            'A indução eletromagnética acontece quando o fluxo magnético através do circuito varia. O sinal negativo representa a oposição da corrente induzida à variação (lei de Lenz).',
      ),
      ActivityQuestion(
        prompt:
            'Como são as linhas do campo magnético fora de um ímã de barra?',
        options: [
          'Saem do polo norte e entram no polo sul.',
          'Saem do polo sul e entram no polo norte.',
          'Formam linhas retas paralelas em toda parte.',
          'Não têm direção definida.',
        ],
        answerIndex: 0,
        formula: 'Fora do ímã: N → S',
        explanation:
            'Por convenção, as linhas de campo saem do polo norte e entram no polo sul fora do ímã. Elas formam curvas fechadas quando consideradas também no interior do ímã.',
      ),
      ActivityQuestion(
        prompt:
            'Qual é a forma das linhas do campo magnético ao redor de um fio retilíneo com corrente?',
        options: [
          'Círculos concêntricos ao redor do fio.',
          'Linhas paralelas ao fio em qualquer ponto.',
          'Linhas que começam no fio e não se fecham.',
          'Não existe campo magnético ao redor do fio.',
        ],
        answerIndex: 0,
        formula: 'Regra da mão direita',
        explanation:
            'A corrente elétrica cria um campo magnético cujas linhas formam círculos ao redor do fio; o sentido é dado pela regra da mão direita.',
      ),
      ActivityQuestion(
        prompt:
            'Como aumentar a intensidade do campo de um eletroímã, mantendo a mesma corrente?',
        options: [
          'Diminuindo o número de espiras.',
          'Aumentando o número de espiras da bobina.',
          'Retirando a bobina do circuito.',
          'Invertendo a cor do fio.',
        ],
        answerIndex: 1,
        formula: 'Campo da bobina ∝ número de espiras',
        explanation:
            'Mais espiras percorridas pela mesma corrente reforçam o campo magnético produzido pela bobina.',
      ),
      ActivityQuestion(
        prompt:
            'Em um transformador ideal, a bobina primária tem 100 espiras e recebe 12 V. A secundária tem 500 espiras. Qual tensão aparece na secundária?',
        options: ['2,4 V', '12 V', '60 V', '600 V'],
        answerIndex: 2,
        formula: 'Vₛ/Vₚ = Nₛ/Nₚ',
        explanation:
            'A razão de espiras é 500/100 = 5. Logo, Vₛ = 12 · 5 = 60 V.',
      ),
    ],
  ),
  ActivitySet(
    subjectName: 'Eletrostática',
    summary: 'Analise cargas elétricas, forças e campo elétrico.',
    keyIdea:
        'Cargas de mesmo sinal se repelem; cargas de sinais opostos se atraem.',
    questions: [
      ActivityQuestion(
        prompt:
            'O que acontece quando duas cargas elétricas positivas são aproximadas?',
        options: [
          'Elas se atraem.',
          'Elas se repelem.',
          'A força entre elas é sempre nula.',
          'Uma carga desaparece.',
        ],
        answerIndex: 1,
        formula: 'Sinais iguais: repulsão',
        explanation:
            'Cargas de mesmo sinal exercem forças de repulsão. Cargas de sinais opostos se atraem.',
      ),
      ActivityQuestion(
        prompt:
            'Uma carga de prova de 2 C sofre uma força elétrica de 10 N. Qual é o campo elétrico local?',
        options: ['0,2 N/C', '5 N/C', '12 N/C', '20 N/C'],
        answerIndex: 1,
        formula: 'E = F ÷ q',
        explanation:
            'O campo elétrico é a força por unidade de carga: E = 10 N ÷ 2 C = 5 N/C.',
      ),
      ActivityQuestion(
        prompt:
            'Se a distância entre duas cargas puntiformes dobra, como muda a força elétrica entre elas?',
        options: [
          'Dobra.',
          'Cai à metade.',
          'Cai a um quarto.',
          'Permanece igual.',
        ],
        answerIndex: 2,
        formula: 'F ∝ 1/r²',
        explanation:
            'A lei de Coulomb depende do inverso do quadrado da distância. Ao dobrar r, a força passa a 1/4 do valor inicial.',
      ),
      ActivityQuestion(
        prompt: 'Para que sentido aponta o campo elétrico em um ponto?',
        options: [
          'Para o sentido da força sobre uma carga de prova positiva.',
          'Sempre para o norte geográfico.',
          'Para o sentido da força sobre qualquer carga negativa.',
          'Não possui sentido.',
        ],
        answerIndex: 0,
        formula: 'E = F/q (q positiva)',
        explanation:
            'A direção e o sentido do campo são definidos pela força que atuaria sobre uma carga de prova positiva.',
      ),
      ActivityQuestion(
        prompt:
            'Ao eletrizar dois corpos por atrito, o que normalmente é transferido entre eles?',
        options: ['Prótons.', 'Nêutrons.', 'Elétrons.', 'Núcleos inteiros.'],
        answerIndex: 2,
        formula: 'Conservação da carga elétrica',
        explanation:
            'Na eletrização por atrito, elétrons passam de um corpo para outro. A carga total do sistema se conserva.',
      ),
    ],
  ),
  ActivitySet(
    subjectName: 'Estática',
    summary: 'Estude equilíbrio de forças e rotação de corpos.',
    keyIdea:
        'No equilíbrio estático, a força resultante e o torque resultante são nulos.',
    questions: [
      ActivityQuestion(
        prompt:
            'Uma força perpendicular de 30 N atua a 0,2 m do eixo. Qual é o módulo do torque?',
        options: ['6 N·m', '15 N·m', '30 N·m', '150 N·m'],
        answerIndex: 0,
        formula: 'τ = F · d',
        explanation:
            'Como a força é perpendicular, τ = 30 N · 0,2 m = 6 N·m. A distância deve ser medida até o eixo de rotação.',
      ),
      ActivityQuestion(
        prompt:
            'Qual condição caracteriza o equilíbrio translacional de um corpo?',
        options: [
          'A velocidade precisa ser zero.',
          'A força resultante precisa ser zero.',
          'A massa precisa ser zero.',
          'O torque precisa ser máximo.',
        ],
        answerIndex: 1,
        formula: 'ΣF = 0',
        explanation:
            'Força resultante nula significa aceleração translacional nula. O corpo pode estar parado ou mover-se com velocidade constante.',
      ),
      ActivityQuestion(
        prompt:
            'Uma força perpendicular de 12 N atua a 0,5 m do eixo. Qual é o torque?',
        options: ['6 N·m', '12 N·m', '24 N·m', '0,24 N·m'],
        answerIndex: 0,
        formula: 'τ = F · d',
        explanation: 'Como a força é perpendicular, τ = 12 · 0,5 = 6 N·m.',
      ),
      ActivityQuestion(
        prompt:
            'Em uma gangorra, uma pessoa de 20 kg senta a 1 m do apoio. A que distância do outro lado uma pessoa de 10 kg deve sentar para equilibrá-la?',
        options: ['0,5 m', '1 m', '2 m', '4 m'],
        answerIndex: 2,
        formula: 'm₁ · d₁ = m₂ · d₂',
        explanation:
            'Para equilibrar os torques, 20 · 1 = 10 · d₂. Assim, d₂ = 2 m.',
      ),
      ActivityQuestion(
        prompt:
            'Qual condição deve ser satisfeita para um corpo estar em equilíbrio rotacional?',
        options: [
          'A velocidade precisa ser máxima.',
          'O torque resultante deve ser zero.',
          'A massa deve ser nula.',
          'A força aplicada deve ser vertical.',
        ],
        answerIndex: 1,
        formula: 'Στ = 0',
        explanation:
            'O equilíbrio rotacional ocorre quando a soma dos torques em torno de um eixo é nula.',
      ),
    ],
  ),
  ActivitySet(
    subjectName: 'Gravitação',
    summary: 'Compreenda o peso, a atração gravitacional e as órbitas.',
    keyIdea: 'A gravidade é uma interação atrativa entre corpos com massa.',
    questions: [
      ActivityQuestion(
        prompt:
            'Qual é o peso aproximado de uma pessoa de 3 kg onde g = 10 m/s²?',
        options: ['0,3 N', '3 N', '30 N', '300 N'],
        answerIndex: 2,
        formula: 'P = m · g',
        explanation:
            'P = 3 kg · 10 m/s² = 30 N. Massa é medida em quilogramas; peso é uma força medida em newtons.',
      ),
      ActivityQuestion(
        prompt:
            'Se a distância entre dois corpos dobra, como muda a força gravitacional entre eles?',
        options: [
          'Dobra.',
          'Cai à metade.',
          'Cai a um quarto.',
          'Permanece igual.',
        ],
        answerIndex: 2,
        formula: 'F ∝ 1/r²',
        explanation:
            'A força é inversamente proporcional ao quadrado da distância. Ao dobrar r, a força passa a 1/2² = 1/4 do valor inicial.',
      ),
      ActivityQuestion(
        prompt:
            'Um corpo de 6 kg pesa 60 N em certo local. Qual é a aceleração gravitacional aproximada?',
        options: ['0,1 m/s²', '6 m/s²', '10 m/s²', '360 m/s²'],
        answerIndex: 2,
        formula: 'g = P ÷ m',
        explanation: 'A aceleração gravitacional é g = 60 ÷ 6 = 10 m/s².',
      ),
      ActivityQuestion(
        prompt: 'O que mantém um satélite em órbita ao redor da Terra?',
        options: [
          'A ausência total de gravidade.',
          'A força gravitacional, que atua como força centrípeta.',
          'O empuxo do ar espacial.',
          'Uma força magnética da Lua.',
        ],
        answerIndex: 1,
        formula: 'F gravitacional = F centrípeta',
        explanation:
            'A gravidade puxa o satélite em direção à Terra e muda continuamente a direção de sua velocidade, mantendo-o em órbita.',
      ),
      ActivityQuestion(
        prompt:
            'Se uma das massas de um par de corpos dobra e a distância entre eles não muda, como fica a força gravitacional?',
        options: [
          'Cai à metade.',
          'Dobra.',
          'Fica quatro vezes maior.',
          'Permanece igual.',
        ],
        answerIndex: 1,
        formula: 'F = G · m₁ · m₂ ÷ r²',
        explanation:
            'A força é diretamente proporcional a cada uma das massas. Dobrar apenas uma delas dobra a força.',
      ),
    ],
  ),
  ActivitySet(
    subjectName: 'Hidrodinâmica',
    summary: 'Descreva fluidos em movimento e a conservação da vazão.',
    keyIdea:
        'Em um escoamento ideal, uma seção menor exige maior velocidade para conservar a vazão.',
    questions: [
      ActivityQuestion(
        prompt:
            'Em um tubo, a área da seção transversal cai à metade. O que ocorre com a velocidade de um fluido incompressível em regime estacionário?',
        options: [
          'Cai à metade.',
          'Permanece igual.',
          'Dobra.',
          'Cai a um quarto.',
        ],
        answerIndex: 2,
        formula: 'A₁v₁ = A₂v₂',
        explanation:
            'Pela equação da continuidade, a vazão se conserva. Se a área cai à metade, a velocidade precisa dobrar para manter A·v constante.',
      ),
      ActivityQuestion(
        prompt:
            'Em um escoamento horizontal ideal, o que tende a acontecer com a pressão onde a velocidade do fluido aumenta?',
        options: [
          'A pressão aumenta.',
          'A pressão diminui.',
          'A pressão não pode ser comparada.',
          'A densidade sempre zera.',
        ],
        answerIndex: 1,
        formula: 'P + ½ρv² = constante',
        explanation:
            'Pela equação de Bernoulli, para a mesma altura, o aumento da energia cinética por volume (½ρv²) corresponde à diminuição da pressão estática.',
      ),
      ActivityQuestion(
        prompt:
            'A água percorre um tubo com área de 0,02 m² e velocidade de 3 m/s. Qual é a vazão?',
        options: ['0,006 m³/s', '0,06 m³/s', '0,6 m³/s', '6 m³/s'],
        answerIndex: 1,
        formula: 'Q = A · v',
        explanation: 'A vazão volumétrica é Q = 0,02 · 3 = 0,06 m³/s.',
      ),
      ActivityQuestion(
        prompt:
            'Em um tubo, a área diminui de 4 cm² para 2 cm². Se a velocidade inicial é 2 m/s, qual é a velocidade na seção menor?',
        options: ['1 m/s', '2 m/s', '4 m/s', '8 m/s'],
        answerIndex: 2,
        formula: 'A₁v₁ = A₂v₂',
        explanation:
            'A área foi reduzida à metade. Para conservar a vazão, a velocidade dobra: v₂ = 4 m/s.',
      ),
      ActivityQuestion(
        prompt:
            'Uma torneira fornece 12 L de água por minuto. Quanto volume ela fornece em 2 minutos?',
        options: ['6 L', '12 L', '14 L', '24 L'],
        answerIndex: 3,
        formula: 'V = Q · t',
        explanation: 'Multiplique a vazão pelo tempo: 12 L/min · 2 min = 24 L.',
      ),
    ],
  ),
  ActivitySet(
    subjectName: 'Hidrostática',
    summary: 'Investigue pressão em fluidos parados e empuxo.',
    keyIdea: 'A pressão hidrostática cresce com a profundidade.',
    questions: [
      ActivityQuestion(
        prompt:
            'Qual é o aumento da pressão da água a 3 m de profundidade? Use ρ = 1000 kg/m³ e g = 10 m/s².',
        options: ['3 000 Pa', '10 000 Pa', '30 000 Pa', '300 000 Pa'],
        answerIndex: 2,
        formula: 'ΔP = ρ · g · h',
        explanation:
            'ΔP = 1000 · 10 · 3 = 30 000 Pa. Esse valor é a pressão a mais em relação à superfície (pressão manométrica).',
      ),
      ActivityQuestion(
        prompt: 'De que depende o módulo do empuxo sobre um corpo imerso?',
        options: [
          'Do peso do fluido deslocado.',
          'Apenas da massa do corpo.',
          'Apenas da profundidade.',
          'Da cor do recipiente.',
        ],
        answerIndex: 0,
        formula: 'E = ρfluido · g · Vdeslocado',
        explanation:
            'Pelo princípio de Arquimedes, o empuxo tem módulo igual ao peso do fluido deslocado. Ele aponta para cima.',
      ),
      ActivityQuestion(
        prompt:
            'Uma força de 200 N atua sobre uma área de 0,04 m². Qual pressão é exercida?',
        options: ['50 Pa', '800 Pa', '5 000 Pa', '8 000 Pa'],
        answerIndex: 2,
        formula: 'P = F ÷ A',
        explanation: 'A pressão é 200 ÷ 0,04 = 5 000 Pa.',
      ),
      ActivityQuestion(
        prompt:
            'No mesmo líquido em repouso, como se comparam as pressões em dois pontos à mesma profundidade?',
        options: [
          'São iguais.',
          'A pressão é maior perto da parede.',
          'A pressão depende do formato do recipiente.',
          'A pressão é sempre nula.',
        ],
        answerIndex: 0,
        formula: 'P = P₀ + ρgh',
        explanation:
            'Em um mesmo fluido, a pressão hidrostática depende da profundidade, da densidade e da gravidade, não do formato do recipiente.',
      ),
      ActivityQuestion(
        prompt:
            'Um objeto com densidade média de 800 kg/m³ é colocado na água, cuja densidade é 1 000 kg/m³. O que acontece?',
        options: [
          'Afunda completamente.',
          'Flutua, ficando parte fora da água.',
          'Fica suspenso no fundo.',
          'A densidade da água cai a zero.',
        ],
        answerIndex: 1,
        formula: 'ρobjeto < ρfluido → flutuação',
        explanation:
            'Como a densidade média do objeto é menor que a da água, o empuxo pode equilibrar seu peso antes de ele ficar totalmente submerso.',
      ),
    ],
  ),
  ActivitySet(
    subjectName: 'Ondulatória',
    summary: 'Relacione frequência, comprimento de onda e propagação.',
    keyIdea:
        'A velocidade de propagação é o produto da frequência pelo comprimento de onda.',
    questions: [
      ActivityQuestion(
        prompt:
            'Uma onda tem comprimento de onda 0,5 m e frequência 8 Hz. Qual é sua velocidade?',
        options: ['0,0625 m/s', '4 m/s', '8,5 m/s', '16 m/s'],
        answerIndex: 1,
        formula: 'v = λ · f',
        explanation:
            'v = 0,5 m · 8 Hz = 4 m/s. Como 1 Hz equivale a 1/s, o resultado fica em m/s.',
      ),
      ActivityQuestion(
        prompt: 'Qual é o período de uma onda com frequência de 5 Hz?',
        options: ['0,2 s', '2 s', '5 s', '25 s'],
        answerIndex: 0,
        formula: 'T = 1 ÷ f',
        explanation:
            'O período é o inverso da frequência: T = 1 ÷ 5 = 0,2 s. A onda completa cinco ciclos por segundo.',
      ),
      ActivityQuestion(
        prompt:
            'Uma onda realiza 4 oscilações por segundo. Qual é seu período?',
        options: ['0,25 s', '2 s', '4 s', '8 s'],
        answerIndex: 0,
        formula: 'T = 1 ÷ f',
        explanation:
            'Com frequência de 4 Hz, T = 1 ÷ 4 = 0,25 s por oscilação.',
      ),
      ActivityQuestion(
        prompt:
            'Um som se propaga a 340 m/s e o eco retorna após 1 s. A que distância está a parede?',
        options: ['170 m', '340 m', '680 m', '34 m'],
        answerIndex: 0,
        formula: 'd = v · t ÷ 2',
        explanation:
            'O som percorre ida e volta: 340 · 1 = 340 m. A parede fica à metade desse percurso, a 170 m.',
      ),
      ActivityQuestion(
        prompt:
            'Quando uma onda passa para outro meio, o que acontece com sua frequência?',
        options: [
          'Permanece a mesma, pois é determinada pela fonte.',
          'Sempre dobra.',
          'Sempre se torna zero.',
          'Depende apenas da amplitude.',
        ],
        answerIndex: 0,
        formula: 'v = λ · f',
        explanation:
            'A frequência é definida pela fonte e se mantém na passagem entre meios. Como a velocidade pode mudar, o comprimento de onda se ajusta.',
      ),
    ],
  ),
  ActivitySet(
    subjectName: 'Óptica',
    summary: 'Explore reflexão, refração e formação de imagens.',
    keyIdea:
        'Na reflexão, os ângulos são medidos em relação à normal à superfície.',
    questions: [
      ActivityQuestion(
        prompt:
            'Um raio incide em um espelho plano com ângulo de 35° em relação à normal. Qual é o ângulo de reflexão?',
        options: ['25°', '35°', '55°', '70°'],
        answerIndex: 1,
        formula: 'θᵢ = θᵣ',
        explanation:
            'A lei da reflexão determina ângulos iguais em relação à normal. Logo, o ângulo refletido também é 35°.',
      ),
      ActivityQuestion(
        prompt: 'Ao passar do ar para a água, um raio de luz geralmente:',
        options: [
          'Aumenta sua velocidade e se afasta da normal.',
          'Diminui sua velocidade e se aproxima da normal.',
          'Mantém sempre a mesma velocidade.',
          'Para de se propagar.',
        ],
        answerIndex: 1,
        formula: 'n = c ÷ v',
        explanation:
            'A água tem índice de refração maior que o ar, então a luz se propaga mais devagar nela. Na incidência oblíqua, o raio refratado se aproxima da normal.',
      ),
      ActivityQuestion(
        prompt: 'Como é a imagem formada por um espelho plano?',
        options: [
          'Real, invertida e maior que o objeto.',
          'Virtual, direita e do mesmo tamanho do objeto.',
          'Real, direita e sempre menor.',
          'Virtual, invertida e ampliada.',
        ],
        answerIndex: 1,
        formula: 'p = p′',
        explanation:
            'O espelho plano forma uma imagem virtual, direita e com distância ao espelho igual à do objeto.',
      ),
      ActivityQuestion(
        prompt:
            'Um espelho esférico tem distância focal de 10 cm. Qual é seu raio de curvatura?',
        options: ['5 cm', '10 cm', '20 cm', '100 cm'],
        answerIndex: 2,
        formula: 'R = 2f',
        explanation:
            'Para um espelho esférico, o raio de curvatura é o dobro da distância focal: R = 2 · 10 = 20 cm.',
      ),
      ActivityQuestion(
        prompt:
            'Ao atravessar um prisma de vidro, qual cor da luz branca sofre maior desvio?',
        options: ['Vermelha.', 'Amarela.', 'Verde.', 'Violeta.'],
        answerIndex: 3,
        formula: 'Dispersão da luz',
        explanation:
            'No vidro, a luz violeta sofre maior refração e desvio que a luz vermelha, separando as cores do espectro.',
      ),
    ],
  ),
  ActivitySet(
    subjectName: 'Termologia',
    summary: 'Estude temperatura, calor e transformações térmicas.',
    keyIdea: 'Calor é energia transferida por diferença de temperatura.',
    questions: [
      ActivityQuestion(
        prompt:
            'Quanto calor é necessário para aquecer 100 g de água em 20 °C? Use c = 1 cal/(g·°C).',
        options: ['100 cal', '200 cal', '2 000 cal', '20 000 cal'],
        answerIndex: 2,
        formula: 'Q = m · c · ΔT',
        explanation:
            'Q = 100 g · 1 cal/(g·°C) · 20 °C = 2 000 cal. A massa, o calor específico e a variação de temperatura determinam o calor sensível.',
      ),
      ActivityQuestion(
        prompt: 'Aproximadamente, 20 °C correspondem a quantos kelvins?',
        options: ['20 K', '253 K', '293 K', '313 K'],
        answerIndex: 2,
        formula: 'T(K) = T(°C) + 273',
        explanation:
            'Somando 273 à temperatura Celsius: 20 + 273 = 293 K. A escala Kelvin começa no zero absoluto.',
      ),
      ActivityQuestion(
        prompt: 'Aproximadamente, 27 °C correspondem a quantos kelvins?',
        options: ['246 K', '273 K', '300 K', '310 K'],
        answerIndex: 2,
        formula: 'T(K) = T(°C) + 273',
        explanation: 'Somando 273 à temperatura Celsius: 27 + 273 = 300 K.',
      ),
      ActivityQuestion(
        prompt:
            'O que geralmente acontece com uma barra metálica quando sua temperatura aumenta?',
        options: [
          'Ela se contrai.',
          'Ela se dilata.',
          'Sua massa dobra.',
          'Seu comprimento não pode mudar.',
        ],
        answerIndex: 1,
        formula: 'ΔL = L₀ · α · ΔT',
        explanation:
            'Ao aquecer um sólido, a agitação das partículas aumenta e, em geral, as dimensões do corpo se expandem.',
      ),
      ActivityQuestion(
        prompt:
            'Durante a ebulição de uma substância pura, sob pressão constante, o que ocorre com sua temperatura?',
        options: [
          'Permanece constante durante a mudança de fase.',
          'Aumenta continuamente.',
          'Cai imediatamente a zero.',
          'Alterna entre dois valores.',
        ],
        answerIndex: 0,
        formula: 'Calor latente: Q = m · L',
        explanation:
            'Durante a mudança de fase, o calor recebido é usado para transformar o estado físico. Para uma substância pura e pressão constante, a temperatura permanece constante.',
      ),
    ],
  ),
];
