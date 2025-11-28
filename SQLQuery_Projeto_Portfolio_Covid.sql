Select *
From ProjetoPortfolioCovid..CovidDeaths
Where continent is not null
order by 3, 4;

--Select *
--From ProjetoPortfolioCovid..CovidVaccinations
--order by 3, 4;

-- Selecionando os dados que vamos utilizar
Select 
	location [Localização], 
	date [Data], 
	total_cases [Total de Casos], 
	new_cases [Novos Casos], 
	total_deaths [Total de Mortes], 
	population [População]
From ProjetoPortfolioCovid..CovidDeaths
order by 1, 2;

-- Observando o Total de Casos VS Total de Mortes + % de Mortes com limite de 2 casas decimais após a vírgula
Select 
	location [Localização], 
	date [Data], 
	total_cases [Total de Casos],  
	total_deaths [Total de Mortes],
	ROUND((total_deaths/total_cases)*100, 2) [% de Mortes]
From ProjetoPortfolioCovid..CovidDeaths
Where location like '%brazil%'
order by 1, 2;

-- Observando o Total de Casos VS Pupulação + % de Infectados com limite de 2 casas decimais após a vírgula
Select 
	location [Localização], 
	date [Data], 
	total_cases [Total de Casos],  
	population [População],
	ROUND((total_cases/population)*100, 2) [% de Infectados]
From ProjetoPortfolioCovid..CovidDeaths
Where location like '%brazil%'
order by 1, 2;

-- Observando os países com a Maior Taxa de Infecção em relação a População
Select 
	location [Localização], 
	population [População],
	MAX(total_cases) [Maior Taxa de Infecção],
	MAX(ROUND((total_cases/population)*100, 2)) [% de Infectados]
From ProjetoPortfolioCovid..CovidDeaths
Group by location, population
order by [% de Infectados] DESC;  

-- Observando Países com a maior Contagem de Mortes / População
-- Aqui, por conta do tipo de dados da coluna (total_deaths), foi necessário aplicar um 'cast as int' 
-- Nesse momento, percebe-se que em algumas instâncias os continentes estão sendo tratados como 'location' e na coluna 'continent' existem valores NULL. 
Select 
	location [Localização],
	MAX(cast(total_deaths as int)) [Contagem de Mortes]
From ProjetoPortfolioCovid..CovidDeaths
-- Where location like '%brazil%'
Where continent is not null
Group by location
order by [Contagem de Mortes] DESC;

-- Realizando divisões por Continentes
Select 
	continent [Continente],
	MAX(cast(total_deaths as int)) [Contagem de Mortes]
From ProjetoPortfolioCovid..CovidDeaths
Where continent is not null
Group by continent
order by [Contagem de Mortes] DESC;

-- Na seleção por 'Localização' e Continente 'NULL', obtém-se maiores números, o que mostra que os dados ainda estão muito 'sujos' e precisam de mais filtragem
Select 
	location [Localização],
	MAX(cast(total_deaths as int)) [Contagem de Mortes]
From ProjetoPortfolioCovid..CovidDeaths
Where continent is null
Group by location
order by [Contagem de Mortes] DESC;

-- Observando o Continente com a maior Taxa de Mortalidade
Select 
	continent [Continente],
	MAX(cast(total_deaths as int)) [Contagem de Mortes]
From ProjetoPortfolioCovid..CovidDeaths
Where continent is not null
Group by continent
order by [Contagem de Mortes] DESC;

-- Números Globais
Select 
	date [Data], 
	SUM(new_cases) [Novos Casos],  
	SUM(cast(new_deaths as int)) [Novas Mortes],
	ROUND(SUM(cast(new_deaths as int))/SUM(new_cases)*100, 2) [% de Mortes]
From ProjetoPortfolioCovid..CovidDeaths
Where continent is not null
Group by date
order by 1, 2;


-- Observando a População Total VS Vacinações
-- Usando CTE (Common Table Expression)
With PopvsVac (continent, location, date, population, new_vaccinations, [Número Atualizado de Vacinações])
as
(
Select 
	dea.continent [Continente],
	dea.location [Localização],
	dea.date [Data],
	dea.population [População],
	vac.new_vaccinations [Novas Vacinações],
	SUM(Cast(vac.new_vaccinations as int)) OVER (Partition by dea.location Order by dea.location, dea.date) [Número Atualizado de Vacinações]
	--([Número Atualizado de Vacinações]/population)*100
From ProjetoPortfolioCovid..CovidDeaths dea
Join ProjetoPortfolioCovid..CovidVaccinations vac
	On dea.location = vac.location
	and dea.date = vac.date
Where dea.continent is not null
--order by 1, 3;
)
Select *, ROUND(([Número Atualizado de Vacinações]/population)*100, 2) [% de Vacinados]
From PopvsVac


-- Tabela temporária

DROP Table if exists #PercentualPopulacaoVacinada
Create Table #PercentualPopulacaoVacinada
(
Continente nvarchar(255),
Localizacao nvarchar(255),
Data datetime,
Populacao numeric,
Novas_vacinacoes numeric,
NumeroAtualizadoDeVacinacoes numeric
)

Insert into #PercentualPopulacaoVacinada
Select 
	dea.continent [Continente],
	dea.location [Localizacao],
	dea.date [Data],
	dea.population [Populacao],
	vac.new_vaccinations [Novas_vacinacoes],
	SUM(Cast(vac.new_vaccinations as int)) OVER (Partition by dea.location Order by dea.location, dea.date) [NumeroAtualizadoDeVacinacoes]
	--([Número Atualizado de Vacinações]/population)*100
From ProjetoPortfolioCovid..CovidDeaths dea
Join ProjetoPortfolioCovid..CovidVaccinations vac
	On dea.location = vac.location
	and dea.date = vac.date
--Where dea.continent is not null
--order by 1, 3;

Select *, ROUND(([NumeroAtualizadoDeVacinacoes]/Populacao)*100, 2) [% de Vacinados]
From #PercentualPopulacaoVacinada


-- Criando VIEWS para armazenar dados interessantes para utilização futura
Create View PercentualPopulacaoVacinada as
Select 
	dea.continent [Continente],
	dea.location [Localizacao],
	dea.date [Data],
	dea.population [Populacao],
	vac.new_vaccinations [Novas_vacinacoes],
	SUM(Cast(vac.new_vaccinations as int)) OVER (Partition by dea.location Order by dea.location, dea.date) [NumeroAtualizadoDeVacinacoes]
	--([Número Atualizado de Vacinações]/population)*100
From ProjetoPortfolioCovid..CovidDeaths dea
Join ProjetoPortfolioCovid..CovidVaccinations vac
	On dea.location = vac.location
	and dea.date = vac.date
Where dea.continent is not null
--order by 1, 3;



