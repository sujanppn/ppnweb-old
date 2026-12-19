using PPN.Entities.Models.ProgramBuilder;
using PPN.Entities.StoredProcedures.Models;
using Repository.Pattern.Repositories;
using Service.Pattern;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace PPN.Service.ProgramBuilder
{
    //public interface IPBCategoryService : IService<PBCategory>
    //{
    //    IQueryable<PBCategory> GetPBCategories();
    //}

    //public class PBCategoryService : Service<PBCategory>, IPBCategoryService
    //{
    //    public PBCategoryService(IRepositoryAsync<PBCategory> repository)
    //        : base(repository)
    //    {
    //    }

    //    public IQueryable<PBCategory> GetPBCategories()
    //    {
    //        return this.Queryable().Where(x => x.DeletedDate == null && x.IsActive);
    //    }
    //}
}
