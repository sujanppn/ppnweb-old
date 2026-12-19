using PPN.Entities.Models.Lookups;
using Repository.Pattern.Repositories;
using Service.Pattern;

namespace PPN.Service.Lookups
{
  
    public interface IRelationService : IService<Relation>
    {
    }
    public class RelationService : Service<Relation>, IRelationService
    {
        public RelationService(IRepositoryAsync<Relation> repository)
            : base(repository)
        {
        }
    }
}
