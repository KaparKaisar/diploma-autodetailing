using System.Collections.Generic;
using System.Linq;

namespace Autodetailing.Patterns
{
    public record ServiceItem(int ServiceId, string Name, decimal BasePrice);
    public record Car(string Brand, string Model, string BodyType); // sedan | suv | minivan

    // Strategy: тапсырыс құнын есептеу алгоритмі ауыстырылады
    public interface IPriceStrategy
    {
        decimal Calculate(IReadOnlyList<ServiceItem> items, Car car);
    }

    // Қызмет бағаларының қосындысы
    public class StandardPricing : IPriceStrategy
    {
        public decimal Calculate(IReadOnlyList<ServiceItem> items, Car car) =>
            items.Sum(i => i.BasePrice);
    }

    // Кузов түріне байланысты үстеме баға: SUV +20%, minivan +30%
    public class BodyTypePricing : IPriceStrategy
    {
        public decimal Calculate(IReadOnlyList<ServiceItem> items, Car car)
        {
            var k = car.BodyType switch { "suv" => 1.2m, "minivan" => 1.3m, _ => 1.0m };
            return items.Sum(i => i.BasePrice) * k;
        }
    }

    // Промокод: 10% жеңілдік
    public class PromoPricing : IPriceStrategy
    {
        public decimal Calculate(IReadOnlyList<ServiceItem> items, Car car) =>
            items.Sum(i => i.BasePrice) * 0.9m;
    }

    // Context
    public class PriceCalculator
    {
        private IPriceStrategy _strategy;
        public PriceCalculator(IPriceStrategy strategy) => _strategy = strategy;
        public void SetStrategy(IPriceStrategy strategy) => _strategy = strategy;
        public decimal OrderTotal(IReadOnlyList<ServiceItem> items, Car car) =>
            _strategy.Calculate(items, car);
    }
}
