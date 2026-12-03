# AI-use log: Religion in Europe, 2036 (Spain)

## 1. Tool, tier and date

| Item | Entry |
|---|---|
| Tool | Claude (Anthropic), chat interface (claude.ai / Claude app) |
| Model | Claude Sonnet 5.5 |
| Tier | Free |
| Dates | 2 December 2026 (evening) to 3 December 2026 |
| Language | Prompts in Ukrainian, outputs in Ukrainian; figures, scenario and tables in English |
| Other AI tools | None |

Note: the assignment says the free version of Gemini is sufficient. I used Claude instead and report it here as the tool actually used. All numbers in the results come from my own R code run on the downloaded data, not from the AI's text.

## 2. Prompts, verbatim, and what I did with each answer

The prompts are copied exactly as I typed them, including typos. Screenshots I attached are noted in brackets.

### Prompt 1
> Привіт, ось завдання з соціології яке потрібно виконати. Як почнемо працювати та яка послідовність:
>
> [followed by the full text of the assignment, pasted as given by the teacher]

- **AI output:** a step-by-step plan (register, get data, recode, cohort table, forecast, back-cast, scenario, MY_FORECAST.md last, email).
- **What I did and why:** I followed the order of the plan because it matches the teacher's list of deliverables and the deadline. I took the advice to start the AI log and the repository early.

### Prompt 2
> давай іти по черзі. Які перші кроки та варіанти зробити, якщо немає поки ні доступу ні файлів? Як покроково їх завантажити/обробити і де?
> яку країну найзручніше обрати? 1

- **AI output:** explained that the Joint EVS/WVS 2017-2022 file covers only one wave and that a trend file is needed; suggested the Netherlands; suggested R in RStudio.
- **What I did and why:** I decided to work in R/RStudio because I already use it in the course. I did **not** keep the Netherlands: see Prompts 3 and 5, where this suggestion turned out to be unreliable for the file I could actually download.

### Prompt 3
> чи є інший сайт ч можливість взяти дані? Бо на цьому підтвердження при реєстрації потрібно чекати 1-3 дні. Чи альтернатив немає і лише чекати?
>
> [screenshot: GESIS AppKit registration page, activation in 1-3 working days]

- **AI output:** suggested the WVSA website (WVS/EVS trend page), which does not require registration, and advised choosing a country with many WVS waves (Spain or Sweden) instead of the Netherlands.
- **What I did and why:** I downloaded the files from WVSA instead of waiting for GESIS, because the deadline did not leave room for a 1-3 day wait.

### Prompt 4
> щоб знати в якому форматі викачати дані, скажи, в чому будемо працювати далі? Ар, Джаиові, пайтон чи щось інше?

- **AI output:** recommended R, format .rds (or .sav as a fallback), not uploading the raw data to GitHub.
- **What I did and why:** downloaded the R (.rds) version; put `*.rds` and `*.zip` in `.gitignore` so that the data file is not redistributed.

### Prompt 5
> ось країни-учасниці.
>
> [screenshot: table of EVS/WVS participating countries and years]

- **AI output:** from the table, Spain has WVS surveys in 1990, 1995, 2000, 2007, 2011 (five waves), Sweden only three WVS waves.
- **What I did and why:** chose **Spain**, because five waves leave enough points for a forecast and for a back-cast.

### Prompt 6
> тоді беремо іспанію. ось я завантажила всі файли.
> як їх правильно відкрити і чи ти можеш їх читати?
>
> [uploaded: Trends_VS_1981_2022 rds zip, Common EVS/WVS Dictionary xlsx, EVS_WVS_ParticipatingCountries xlsx]

- **AI output:** said it could read the two Excel files but could not open the .rds file; gave R code to open it; from the Common Dictionary listed the variables for country, year, birth year, age, weight, and the three religion dimensions (F034, F063, F025, F028); warned that F050 (belief in God) is missing in WVS wave 5.
- **What I did and why:** opened the .rds myself in RStudio. I used F034, F025 and F028 for believing, belonging and practising, and did not use F050 because of the missing wave.

### Prompt 7
> вийшло відкрити дані через Ар.
> код який ти надіслав трохи неправильний цьому. Я перевірила, у файлі колонка хвилі називається S002 (або S002VS великими літерами), а не S002vs. Показує помилку

- **AI output:** corrected the code with `names(d) <- toupper(names(d))` and kept `S002VS` as the wave variable.
- **What I did and why:** I found the error myself (the AI copied the variable name from the dictionary, but the real column names in the file are upper case) and used the fix.

### Prompt 8
> ось що вийшло:
>
> [3 screenshots: R output of the wave and year counts, the tables of F034, F025, F028, the summary of birth year and age, and the labels of F028]

- **AI output:** confirmed Spain has five waves (1990, 1995, 2000, 2007, 2011; 6,319 respondents); explained the codes and wrote the recoding code (believing = F034 equal to 1; belonging = F025 above 0; practising = F028 in 1-3 for monthly and 1-2 for weekly), birth cohorts and a table by cohort and wave.
- **What I did and why:** ran the code. I checked the F028 value labels in the data itself (`attributes(es$F028)$labels`) before accepting the "monthly" threshold.

### Prompt 9
> З того, що я бачу, в таблиці проаусків, немає пропущеної інформації по хвилях. Вага всюди 1
>
> [4 screenshots: tables of missing shares, totals and cohorts by wave, and the data viewer]

- **AI output:** corrected my reading: missing values do exist but are small (about 0.5-5.4% depending on variable and wave) and are excluded; weights equal 1, so means are unweighted; and **flagged that belonging equals exactly 100% in 2000**, which looked like a data artefact.
- **What I did and why:** I wrote in the methods that missing values (0.5-5.4%) are dropped and no weights are used. I did not trust the 100% and checked it (Prompt 10).

### Prompt 10
> тут є нулі в 2000.
>
> [screenshot: `table(es$year, es$F025)` and `attributes(es$F025)$labels`]

- **AI output:** read the table carefully: in 2000 there are **no** respondents with code 0 (no denomination), while the other years have 166-277. Concluded that this wave is coded differently, and that belonging for 2000 should be excluded.
- **What I did and why:** I excluded 2000 for belonging only (believing and practising use all five waves). The labels for F025 are not stored in the file (`NULL`), so code 0 = "no denomination" rests on the Common EVS/WVS Dictionary and my codebook, see section 3.

### Prompt 11
> ось, надсилаю:
>
> [3 screenshots: forecast table `fc` and back-cast table `bc` from R]

- **AI output:** explained two scenarios for 2036 (cohort + age model, "continued decline", and cohort replacement only), reported the ranges, and interpreted the back-cast: the cohort + age model is within 2-5 percentage points for 2011, while predicting 2007 from data up to 2000 fails by up to about 15 points because of the sharp drop after 2000. It also pointed out that the bootstrap intervals show only sampling error and that the real range is the span of both scenarios.
- **What I did and why:** I report the **range across both scenarios** (not the narrow bootstrap interval) as the forecast, and I state the weak back-cast for 2007 in the scenario, because it is the honest limit of the method.

### Prompt 12
> ось графіки. Перевір, будь ласка
>
> перевір, що всі пидписи англійською, для вставляння у фінальнийз звіт чи документ
>
> [attached: fig1_cohorts.png, fig2_forecast.png, screenshot of the R console]

- **AI output:** reviewed the figures; suggested English labels, the 2036 tick on the axis, a grey bar for the scenario range, and captions on the omitted 2000 belonging point and the approximate comparison; gave replacement plotting code.
- **What I did and why:** ran the new code and replaced the figures, so that they can go into the report without Ukrainian text.

### Prompt 13
> Ось оновлені рисунки англійською мовою. Підписи когорт відобразилися правильно. Нехай всі підписи і сценарій будуть англійською
>
> [attached: new fig1_cohorts_1.png, fig2_forecast_1.png]

- **AI output:** confirmed the figures; wrote a one-page scenario in English (`scenario.md`).
- **What I did and why:** I added links to the result tables (the CSV files in this repository) in `scenario.md`, so that every number in the scenario can be opened and checked easily.

### Prompt 14
> Ось так зробила. MY_FORECAST.md допишу, давай зараз напишеш лог згідно всіх вимог викладача, включно з тим яка модель використана, які уточнюючі запитання я ставила
>
> [screenshot: GitHub repository with the files]

- **AI output:** a draft of this log.
- **What I did and why:** I reviewed the draft and completed the missing details (tier, dates, my edit to the scenario). The log was drafted by the AI from the conversation; the prompts are copied from the chat.

## 3. Claims checked against named sources

1. **Spain's waves.** Claim: Spain has five WVS surveys (1990, 1995, 2000, 2007, 2011) in the file. Checked against (a) `EVS_WVS_ParticipatingCountries_June2024.xlsx` and (b) my own count in R, `es |> count(S002VS, S020)`, which gave exactly these five years (1,189 to 1,510 respondents each, 6,319 in total). Result: confirmed. The Trend file I downloaded contains only the WVS surveys for Spain; the EVS surveys (1981-2017/2018) are in a separate file and were not used.
2. **Meaning of the variables.** Claim: F034 is "Religious person", F025 is "Religious denomination (major groups)", F028 is "How often do you attend religious services". Checked against the Common EVS/WVS Dictionary (v. 2021, `Common_EVS_WVS_Dictionary_IVS.xlsx`) and, for F028, against the value labels stored in the data (`attributes(es$F028)$labels`: 1 = more than once a week ... 8 = never practically never). Result: confirmed.
3. **Data problem in F025, 2000.** Claim by the AI: belonging in 2000 (100%) is an artefact. Checked in the data: `table(es$year, es$F025)` shows zero respondents with code 0 in 2000, against 166-277 in the other years. Result: confirmed in the data. The reason for the missing code is not confirmed in the codebook; the wave was excluded for belonging to be safe.
4. **Variable names in the file.** Claim by the AI: the wave variable is `S002vs`. Checked in the data: the real names are upper case (`S002VS`). Result: **the AI was wrong**; corrected with `toupper(names(d))`.

## 4. Where the AI was wrong or I did not accept its output

- Wrong variable name (`S002vs` instead of `S002VS`), see above.
- The AI first suggested the Netherlands without knowing which waves exist in the WVS part of the file; I used the country table instead and chose Spain.
- The AI guessed that the trend file might combine EVS and WVS for Spain; my own wave count showed only five WVS surveys, so I treated the file accordingly.
- The AI's own reading of the missing-value table was corrected by me (Prompt 9).
- The 100% belonging in 2000 was flagged by the AI but only counted after I checked it in the data.

## 5. What I did without the AI

- Downloading, registering and organising the files and the GitHub repository.
- Running all the code and checking the outputs.
- Writing `MY_FORECAST.md`: my own forecast, written in my own words after the analysis, without AI help.

## 6. Limits I know about

- The data end in 2011, so the 2036 forecast is a 25-year extrapolation; the back-cast for 2007 shows that the method does not foresee sharp turning points.
- The 2036 population is approximated by adults aged 18-90 with equal weight per age group.
- "Believing" is measured as describing oneself as a religious person (F034), not as belief in God.
- The explanation in the scenario that belonging often works as a cultural or family label is an interpretation; I did not test it with these data.
