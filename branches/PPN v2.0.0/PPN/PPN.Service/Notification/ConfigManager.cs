using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using PPN.Entities.Models.Notification;
using PPN.Entities.Models.Sports;
using Service.Pattern;
using Repository.Pattern.Repositories;

namespace PPN.Service.Notification
{

    public interface IConfigManager : IService<QueuedEmail>
    {
        string GetValue(string key);
    }

    public class InMemoryConfigManager : Service<QueuedEmail>, IConfigManager
    {
        public InMemoryConfigManager(IRepositoryAsync<QueuedEmail> repository)
            : base(repository)
        {
        }
        private static readonly IDictionary<string, string> Values = new Dictionary<string, string>
        {
            {"type", "InMemmory"}
        };

        public string GetValue(string key)
        {
            string value;

            if (Values.TryGetValue(key, out value))
            {
                return value;
            }

            return "Key not found!";
        }
    }

    
}
