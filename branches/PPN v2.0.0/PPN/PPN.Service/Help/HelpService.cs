using CodeFirstStoredProcs;
using PPN.Entities;
using PPN.Entities.Models.Help;
using PPN.Entities.StoredProcedures.Models.Lookup;
using Repository.Pattern.Repositories;
using Service.Pattern;

namespace PPN.Service.Help
{
    public interface IHelpService : IService<HelpContent>
    {
    }

    public class HelpService : Service<HelpContent>, IHelpService
    {
        public HelpService(IRepositoryAsync<HelpContent> repository)
            : base(repository)
        {
        }
    }
    public interface IPPNPressRelease
    {
        void Update(ref PPNPressRelease_UpdateInput model);

        PPNPressReleasePagination Get(PPNPressRelease_GetInput model);

    }
    public class PPNPressRelease : IPPNPressRelease
    {

        private readonly PPNContextSp _ppnStoredProcs;
        public PPNPressRelease(PPNContextSp pPNContextSp)
        {
            _ppnStoredProcs = pPNContextSp;
          //  _ppnStoredProcs = new PPNContextSp();
        }

        public PPNPressReleasePagination Get(PPNPressRelease_GetInput model)
        {
            var sp = new StoredProc<PPNPressRelease_GetInput>(typeof(PPNPressReleaseModel), typeof(Pagination)).HasName("[sp.PPNPressRelease.Get]");
            var rl = _ppnStoredProcs.ExecSp(sp, model);
            var paginationList = rl.ToList<Pagination>();
            Pagination paginationItm = null;
            if (paginationList.Count > 0) { paginationItm = paginationList[0]; }
            var orgP = new PPNPressReleasePagination
            {
                PressRelease = rl.ToList<PPNPressReleaseModel>(),
                Pagination = paginationItm
            };
            return orgP;
           
        }

        public void Update(ref PPNPressRelease_UpdateInput model)
        {
            var sp = new StoredProc<PPNPressRelease_UpdateInput>().HasName("[sp.PPNPressRelease.Update]");
            _ppnStoredProcs.ExecSp(sp, model);
        }
    }
}
