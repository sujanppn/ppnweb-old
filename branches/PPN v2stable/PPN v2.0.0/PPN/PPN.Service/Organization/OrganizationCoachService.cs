using System;
using System.Data;
using System.Data.SqlClient;
using System.Linq;
using CodeFirstStoredProcs;
using PPN.Entities;
using PPN.Entities.Models.Organization;
using PPN.Entities.StoredProcedures.Models.Org;
using Repository.Pattern.Repositories;
using Service.Pattern;
using System.Collections.Generic;
using PPN.Entities.StoredProcedures.Models;

namespace PPN.Service.Organization
{
    public interface IOrganizationCoachService : IService<OrganizationCoach>
    {
        int GetOrgIdOfCoach(int coachId);
        OrganizationInfo GetOrgInfoOfCoach(int coachId);
        OrganizationInfo GetOrgInfoByTeamCoachId(int teamCoachId);
        bool IfUserIsAdmin(int organizationId, int userId);
        void OrgCoachUpdate(ref OrgCoachUpdateInputModel model);

        List<CoachUserid> OrgAdminCoachListGet(int organizationId);
        List<int> OrgAdminCoachListGetByCode(int organizationId);

        void OrgCoachOwnerUpdate(int orgId, int assignedOwnerUserId, int userId, ref string msgType, ref string msgText);

        //sp.OrganizationCoach.Update
    }

    public class OrganizationCoachService : Service<OrganizationCoach>, IOrganizationCoachService
    {
        private readonly PPNContextSp _ppnStoredProcs;
        public OrganizationCoachService(IRepositoryAsync<OrganizationCoach> repository)
            : base(repository)
        {
            _ppnStoredProcs = new PPNContextSp();
        }

        public int GetOrgIdOfCoach(int coachId)
        {
            var orgId = Query(x => x.CoachId == coachId).Select(x => x.OrganizationId).FirstOrDefault();
            if (orgId == null)
            {
                return 0;
            }
            return orgId ?? 0;
        }

        public OrganizationInfo GetOrgInfoOfCoach(int coachId)
        {
            return Query(x => x.CoachId == coachId).Select(x => x.OrganizationInfo).FirstOrDefault();
        }

        public OrganizationInfo GetOrgInfoByTeamCoachId(int teamCoachId)
        {
            var p = new SqlParameter[1];
            p[0] = new SqlParameter("@SeasonTeamCoachId", teamCoachId);

            var sp = new StoredProc("[sp.OrganizationInfo.GetBySeasonTeamCoachId]", typeof(OrganizationInfo));
            var rl = _ppnStoredProcs.ExecSp(sp, p);
            var orgInfo = rl.ToList<OrganizationInfo>().FirstOrDefault();
            return orgInfo;
        }

        public bool IfUserIsAdmin(int organizationId, int userId)
        {
            var isAdminUser = false;
            var p = new SqlParameter[3];
            p[0] = new SqlParameter("@OrganizationId", organizationId);
            p[1] = new SqlParameter("@RequestingUserId", userId);
            p[2] = new SqlParameter("@IsAdmin", SqlDbType.VarChar, 8000)
            {
                Direction = ParameterDirection.Output
            };

            var sp = new StoredProc("[sp.OrganizationInfo.IfAdmin]");
            var rl = _ppnStoredProcs.ExecSp(sp, p);
            if (p[2].Value != null)
            {
                isAdminUser = Convert.ToBoolean(int.Parse(p[2].Value.ToString()));
                //bool.TryParse(p[2].Value.ToString(), out isAdminUser);
            }
            return isAdminUser;
        }

        public void OrgCoachUpdate(ref OrgCoachUpdateInputModel model)
        {
            var sp = new StoredProc<OrgCoachUpdateInputModel>().HasName("[sp.OrganizationCoach.Update]");
            _ppnStoredProcs.ExecSp(sp, model);
        }


        public List<CoachUserid> OrgAdminCoachListGet(int organizationId)
        {
            var p = new SqlParameter[1];
            p[0] = new SqlParameter("@OrganizationId", organizationId);
            var sp = new StoredProc("[sp.OrganizationAdminCoachList.Get]", typeof(CoachUserid));
            var rl = _ppnStoredProcs.ExecSp(sp, p);
            return rl.ToList<CoachUserid>();
        }

        public List<int> OrgAdminCoachListGetByCode(int organizationId)
        {
            var p = new SqlParameter[1];
            p[0] = new SqlParameter("@OrganizationId", organizationId);
            var sp = new StoredProc("[sp.OrgAdminList.GetByCode]", typeof(NotificationCoachGetListModel));
            var rl = _ppnStoredProcs.ExecSp(sp, p);

            return rl.ToList<NotificationCoachGetListModel>().Where(x => x.BlockPushNotification == false).Select(x => x.UserId).ToList();
        }

        public void OrgCoachOwnerUpdate(int orgId, int assignedOwnerUserId, int userId, ref string msgType, ref string msgText)
        {
            var p = new SqlParameter[5];
            p[0] = new SqlParameter("@OrganizationId", orgId);
            p[1] = new SqlParameter("@RequestingUserId", userId);
            p[2] = new SqlParameter("@AssignedOwnerUserId", assignedOwnerUserId);

            p[3] = new SqlParameter("@MsgType", SqlDbType.VarChar, 8000)
            {
                Direction = ParameterDirection.Output
            };
            p[4] = new SqlParameter("@MsgText", SqlDbType.VarChar, 8000)
            {
                Direction = ParameterDirection.Output
            };

            var sp = new StoredProc("[sp.OrgOwner.Change]");
            var rl = _ppnStoredProcs.ExecSp(sp, p);

            msgType = p[3].Value.ToString();
            msgText = p[4].Value.ToString();
        }

    }
}
