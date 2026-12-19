using CodeFirstStoredProcs;
using PPN.Entities;
using PPN.Entities.Models.Organization;
using PPN.Entities.StoredProcedures.Models;
using PPN.Entities.StoredProcedures.Models.Lookup;
using PPN.Entities.StoredProcedures.Models.Message;
using Repository.Pattern.Repositories;
using Service.Pattern;
using System.Data.SqlClient;
using System.Linq;

namespace PPN.Service.Organization
{
    public interface IRecruitingCoachService : IService<RecruitingCoach>
    {
        void RecruitingEmailUpdate(ref RecruitingEmailUpdateInput input);
        RecruitingEmailPagination RecruitingEmailsGet(CommonOrgBasicTimeZonePagingInputModel input);

        RecruitingEmailDetail RecruitingEmailDetail(int recruitingEmailId,int requestingUserId,string timeZoneIdentifier);
    }
    public class RecruitingCoachService : Service<RecruitingCoach>, IRecruitingCoachService
    {
        private readonly PPNContextSp _ppnStoredProcs;
        public RecruitingCoachService(IRepositoryAsync<RecruitingCoach> repository)
            : base(repository)
        {
            _ppnStoredProcs = new PPNContextSp();
        }

        public void RecruitingEmailUpdate(ref RecruitingEmailUpdateInput input)
        {
            var sp = new StoredProc<RecruitingEmailUpdateInput>().HasName("[Sp.RecruitingEmail.Update]");
            _ppnStoredProcs.ExecSp(sp, input);
        }

        public RecruitingEmailPagination RecruitingEmailsGet(CommonOrgBasicTimeZonePagingInputModel input)
        {
            var sp = new StoredProc<CommonOrgBasicTimeZonePagingInputModel>(typeof(RecruitingEmailModel), typeof(Pagination)).HasName("[Sp.RecruitingEmail.GetList]");
            var rl = _ppnStoredProcs.ExecSp(sp, input);
            var paginationList = rl.ToList<Pagination>();
            Pagination paginationItem = null;
            if (paginationList.Count > 0) { paginationItem = paginationList[0]; }
            var result = new RecruitingEmailPagination { RecruitingEmails = rl.ToList<RecruitingEmailModel>(), Pagination = paginationItem };
            return result;
        }

        public RecruitingEmailDetail RecruitingEmailDetail(int recruitingEmailId, int requestingUserId, string timeZoneIdentifier)
        {

            var p = new SqlParameter[3];
            p[0] = new SqlParameter("@RecruitingEmailId", recruitingEmailId);
            p[1] = new SqlParameter("@RequestingUserId", requestingUserId);
            p[2] = new SqlParameter("@TimeZoneIdentifier", timeZoneIdentifier);

            var sp = new StoredProc("[Sp.RecruitingEmail.GetDetail]", typeof(RecruitingEmailModel), typeof(RecruitingMemberModel), typeof(RecruitingCoachListModel));
            var rl = _ppnStoredProcs.ExecSp(sp, p);

            var model = new RecruitingEmailDetail();
            model.RecruitingEmail = rl.ToList<RecruitingEmailModel>().FirstOrDefault();
            model.Members = rl.ToList<RecruitingMemberModel>().ToList();
            model.RecruitingCoachList = rl.ToList<RecruitingCoachListModel>().ToList();

            return model;
        }
    }
}
