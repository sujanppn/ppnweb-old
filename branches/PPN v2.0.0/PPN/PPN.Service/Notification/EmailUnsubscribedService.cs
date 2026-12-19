using CodeFirstStoredProcs;
using PPN.Entities;
using PPN.Entities.Models.Notification;
using PPN.Entities.StoredProcedures.Notification;
using PPN.Service.User;
using Repository.Pattern.Repositories;
using Service.Pattern;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace PPN.Service.Notification
{
    public interface IEmailUnsubscribedService : IService<EmailUnsubscribed>
    {
        List<int> GetEmailUnsubscribedUsers(int? organizationId);
        bool CheckIfEmailIsUnsubscribedFromSystem(int userId);
        bool CheckIfEmailIsUnsubscribedFromSystem(string email);
        bool CheckIfEmailIsUnsubscribed(int userId, int? organizationId);
        bool CheckIfEmailIsUnsubscribed(string email, int? organizationId);
        List<OrgEmailSubscription> UserOrgSubscriptions(int requestingUserId, int sportsId,string rootUrl="");
        List<OrgEmailSubscription> UserOrgSubscriptions(string email, int? requestingUserId, int sportsId, string rootUrl = "");
        bool UnsubscribeEmail(string email, int? userId,int? orgId);
        bool ReSubscribeEmail(string email, int userId, int? orgId);

    }

    public class EmailUnsubscribedService : Service<EmailUnsubscribed>, IEmailUnsubscribedService
    {
        private readonly PPNContextSp _ppnStoredProcs;
        private readonly IUserInfoService _userInfoService;
        public EmailUnsubscribedService(IRepositoryAsync<EmailUnsubscribed> repository, IUserInfoService userInfoService)
            : base(repository)
        {
            _ppnStoredProcs = new PPNContextSp();
            _userInfoService = userInfoService;
        }

        public List<int> GetEmailUnsubscribedUsers(int? organizationId)
        {
            return this.Query(x => x.DeletedDate == null && (x.OrganizationId == organizationId || x.OrganizationId == null)).Select(x => x.UserId ?? 0).ToList();
        }

        public bool CheckIfEmailIsUnsubscribedFromSystem(int userId)
        {
            var count = this.Query(x => x.UserId == userId && x.OrganizationId == null).Select().Count();
            if (count > 0)
            {
                return true;
            }
            else
            {
                return false;
            }
        }

        public bool CheckIfEmailIsUnsubscribedFromSystem(string email)
        {
            var count = this.Query(x => x.OrganizationId == null && x.Email == email).Select().Count();
            if (count > 0)
            {
                return true;
            }
            else
            {
                return false;
            }
        }

        public bool CheckIfEmailIsUnsubscribed(int userId, int? organizationId)
        {
            var count = this.Query(x => x.UserId == userId && (x.OrganizationId == null || x.OrganizationId == organizationId)).Select().Count();
            if (count > 0)
            {
                return true;
            }
            else
            {
                return false;
            }
        }

        public bool CheckIfEmailIsUnsubscribed(string email, int? organizationId)
        {
            var user = _userInfoService.GetUserByEmail(email);
            var userId = 0;
            if (user != null)
	        {
		        userId = user.UserId;
	        }
            var count = this.Query(x => (x.Email == email || x.UserId == userId) && (x.OrganizationId == null || x.OrganizationId == organizationId) && x.DeletedDate == null).Select().Count();
            if (count > 0)
            {
                return true;
            }
            else
            {
                return false;
            }
        }

        public List<OrgEmailSubscription> UserOrgSubscriptions(int requestingUserId, int sportsId, string rootUrl = "")
        {
            var sp = new StoredProc("[sp.UserOrgSubscriptions.Get]", typeof(OrgEmailSubscription));
            var p = new System.Data.SqlClient.SqlParameter[3];
            p[0] = new System.Data.SqlClient.SqlParameter("@RequestingUserId", requestingUserId);
            p[1] = new System.Data.SqlClient.SqlParameter("@SportsId", sportsId);
            p[2] = new System.Data.SqlClient.SqlParameter("@RootUrl", rootUrl);
            
            var rl = _ppnStoredProcs.ExecSp(sp, p);

            return rl.ToList<OrgEmailSubscription>(); 
        }

        public List<OrgEmailSubscription> UserOrgSubscriptions(string email, int? requestingUserId, int sportsId,string rootUrl="")
        {
            var sp = new StoredProc("[sp.UserOrgSubscriptions.Get]", typeof(OrgEmailSubscription));
            var p = new System.Data.SqlClient.SqlParameter[4];
            p[0] = new System.Data.SqlClient.SqlParameter("@RequestingUserId", requestingUserId);
            p[1] = new System.Data.SqlClient.SqlParameter("@SportsId", sportsId);
            p[2] = new System.Data.SqlClient.SqlParameter("@Email", email);
            p[3] = new System.Data.SqlClient.SqlParameter("@RootUrl", rootUrl);
            var rl = _ppnStoredProcs.ExecSp(sp, p);

            return rl.ToList<OrgEmailSubscription>(); 
        }

        public bool UnsubscribeEmail(string email, int? userId, int? orgId)
        {
            var data = new EmailUnsubscribed();
            data.UserId = userId;
            data.Email = email;
            data.OrganizationId = orgId ==0 ? (int?)null: orgId;
            data.CreatedBy = userId;
            data.CreatedDate = DateTime.UtcNow;

            var ifexists =
                this.Query(
                    x => x.UserId == userId && x.OrganizationId == orgId && x.Email == email && x.DeletedDate == null)
                    .Select()
                    .Any();
            if (!ifexists)
            {
                this.Insert(data);
                
            }
            return true;
        }

        public bool ReSubscribeEmail(string email, int userId, int? orgId)
        {
           if (orgId == 0)
                orgId = null;
            var data =this.Query(x => x.UserId == userId && x.OrganizationId == orgId && x.Email == email && x.DeletedDate == null)
                    .Select().FirstOrDefault();
            if (data != null)
            {
                data.DeletedDate = DateTime.UtcNow;
                this.Update(data);
                
            }
            return true;
        }
    }
}
