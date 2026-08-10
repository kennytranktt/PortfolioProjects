select *
from portfolio_project..CovidDeaths
order by 3,4;

--select *
--from portfolio_project..CovidVaccinations
--order by 3,4;

--Selecting the wanted data
select Location, date, total_cases, new_cases, total_deaths, population
from portfolio_project..CovidDeaths
order by 1,2;

--Total cases vs Total deaths in the USA
select Location, date, total_cases, total_deaths, (total_deaths/total_cases)*100 as DeathPercentage
from portfolio_project..CovidDeaths
where location like '%states%'
order by 1,2;

--Total cases vs Population in the USA
select Location, date, total_cases, population, (total_cases/population)*100 as PercentagePopulationInfected
from portfolio_project..CovidDeaths
where location like '%states%'
order by 1,2;

--Countries with highest infection rate compared to population
select Location, MAX(total_cases) as HighestInfectionCount, population, MAX((total_cases/population))*100 as PercentagePopulationInfected
from portfolio_project..CovidDeaths
group by Location, population
order by PercentagePopulationInfected desc;

--Showing countries with highest death count per population
select Location, MAX(total_deaths) as TotalDeathCount
from portfolio_project..CovidDeaths
where continent is not null
group by Location
order by TotalDeathCount desc;

--Showing continent with highest death count per population
select location, MAX(total_deaths) as TotalDeathCount
from portfolio_project..CovidDeaths
where continent is null
group by location
order by TotalDeathCount desc;

--Global Numbers
select sum(new_cases) as total_cases, sum(cast(new_deaths as int)) as total_death, sum(cast(new_deaths as int))/sum(new_cases)*100 as DeathPercentage
from portfolio_project..CovidDeaths
--where location like '%states%'
where continent is not null
order by 1,2;

-- Looking at Total population vs Vaccinations
With PopvsVac (continent, location, date, population, new_vaccinations, RollingPeopleVaccinated) 
as 
(
select dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations, 
sum(cast(vac.new_vaccinations as int)) over (partition by dea.location order by dea.location, 
dea.date) as RollingPeopleVaccinated
From portfolio_project..CovidDeaths dea
Join portfolio_project..CovidVaccinations vac
	On dea.location = vac.location
	and dea.date = vac.date
where dea.continent is not null
)
select *, (RollingPeopleVaccinated/population)*100 as PercentVaccinated
from PopvsVac

--Temp Table
Drop table if exists #PercentPopulationVaccinated
Create table #PercentPopulationVaccinated
(
continent nvarchar(255),
location nvarchar(255),
Date datetime,
Population numeric,
New_Vaccinations numeric,
RollingPeopleVaccinated numeric
)

insert into #PercentPopulationVaccinated
select dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations, 
sum(cast(vac.new_vaccinations as int)) over (partition by dea.location order by dea.location, 
dea.date) as RollingPeopleVaccinated
From portfolio_project..CovidDeaths dea
Join portfolio_project..CovidVaccinations vac
	On dea.location = vac.location
	and dea.date = vac.date
where dea.continent is not null

select *, (RollingPeopleVaccinated/population)*100 as PercentVaccinated
from #PercentPopulationVaccinated

-- View for later visuals 
DROP VIEW IF EXISTS PercentPopulationVaccinated;
GO
Create view PercentPopulationVaccinated as
select dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations, 
sum(cast(vac.new_vaccinations as int)) over (partition by dea.location order by dea.location, 
dea.date) as RollingPeopleVaccinated
From portfolio_project..CovidDeaths dea
Join portfolio_project..CovidVaccinations vac
	On dea.location = vac.location
	and dea.date = vac.date
where dea.continent is not null

SELECT * 
FROM PercentPopulationVaccinated;