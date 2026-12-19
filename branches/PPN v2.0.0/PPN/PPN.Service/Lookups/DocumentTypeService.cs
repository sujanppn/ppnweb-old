using PPN.Entities.Models.Lookups;
using Repository.Pattern.Repositories;
using Service.Pattern;

namespace PPN.Service.Lookups
{
   
    public interface IDocumentTypeService : IService<DocumentType>
    {
    }

    public class DocumentTypeService : Service<DocumentType>, IDocumentTypeService
    {
        public DocumentTypeService(IRepositoryAsync<DocumentType> repository)
            : base(repository)
        {
        }
    }
}
