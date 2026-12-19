using System;
using System.Linq;
using PPN.Entities.Models.User;
using Repository.Pattern.Repositories;
using Service.Pattern;
using System.Collections.Generic;
using PPN.Entities.Core;
using PPN.Entities.Models.Notification;
using PPN.Entities;
using PPN.Entities.StoredProcedures.Models.Lookup;
using PPN.Entities.StoredProcedures.Models.Org;
using CodeFirstStoredProcs;

namespace PPN.Service.User
{

    /// <summary>
    ///     Add any custom business logic (methods) here
    /// </summary>
    public interface IUserInfoService : IService<UserInfo>
    {
        bool IsExistingUser(string email);
        UserInfo GetUserByEmail(string email);
        //IEnumerabble<UserInfo> GetUserByGuid(Guid guid);
        UserInfo GetUserById(int id);

        UserInfo GetUserByName(string userName);

        UserInfo GetUserByGuid(Guid id);

        string[] GetUserNames(int[] userIds);

        IQueryFluent<UserInfo> GetUsersByEmails(List<string> emails);

        IPagedList<UserInfo> SearchUsers(string query, int pageIndex, int pageSize);

        IList<UserInfo> GetUsersByIds(int[] userIds);

        IPagedList<OrganizationUser> GetAllUsers(string query, int pageIndex, int pageSize, int organizationId = 0,string usertype="");

        string GetUserEditionCategory(string userName);
        void CheckAllowEditPlayerProfile(ref CheckAllowEditPlayerProfileInputModel model);

        OrganizationActiveUsersDetails GetTotalActiveUsersDetails();
        DailyActiveUsers GetDailyActiveUsersLog();
    }


    public class UserInfoService : Service<UserInfo>, IUserInfoService
    {
        private readonly IRepositoryAsync<UserInfo> _repository;
        private readonly PPNContextSp _ppnStoredProcs;

        public UserInfoService(IRepositoryAsync<UserInfo> repository)
            : base(repository)
        {
            _repository = repository;
            _ppnStoredProcs = new PPNContextSp();
        }

        public bool IsExistingUser(string email)
        {
            var count = base.Queryable().Count(x => x.UserEmail == email && x.DeletedDate == null);
            //var count = _repository.Query(x => x.UserEmail == email).Select().Count();

            if (count == 0)
                return true;
            return false;
        }

        public UserInfo GetUserByGuid(Guid id)
        {
            return _repository.Query(x => x.UserCode == id && x.DeletedDate == null).Select().SingleOrDefault();

        }

        public UserInfo GetUserByName(string userName)
        {
            return _repository.Query(x => x.UserName == userName && x.DeletedDate == null).Select().SingleOrDefault();
        }

        public UserInfo GetUserById(int id)
        {
            return _repository.Query(x => x.UserId == id && x.DeletedDate == null).Select().SingleOrDefault();
        }

        public UserInfo GetUserByEmail(string email)
        {
            return _repository.Query(x => x.UserEmail == email && x.DeletedDate == null).Select().SingleOrDefault();
        }

        public override void Update(UserInfo entity)
        {
            // e.g. add business logic here before inserting
            base.Update(entity);
        }
        //Update
        public override void Insert(UserInfo entity)
        {
            // e.g. add business logic here before inserting
            base.Insert(entity);
        }

        public override void Delete(object id)
        {
            // e.g. add business logic here before deleting
            base.Delete(id);
        }

        public string[] GetUserNames(int[] userIds)
        {
            string[] userNames = this.Query(x => userIds.Contains(x.UserId) && x.DeletedDate == null).Select(x => x.UserName).ToArray();
            return userNames;
        }

        public IQueryFluent<UserInfo> GetUsersByEmails(List<string> emails)
        {
            return this.Query(x => emails.Contains(x.UserEmail) && x.DeletedDate == null).Include(x => x.EditionCategory);
        }

        public IPagedList<UserInfo> SearchUsers(string query, int pageIndex, int pageSize)
        {
            var searchquery = _repository.Queryable();
            if (!String.IsNullOrEmpty(query))
                searchquery = searchquery.Where(x => x.UserName.Contains(query)||x.FirstName.Contains(query)||x.LastName.Contains(query)||x.UserEmail.Contains(query));
          //  ((IOrderedQueryable<UserInfo>) searchquery).ThenBy(qe => qe.CreatedDate);
            searchquery = searchquery.Where(x => x.DeletedDate == null);
            searchquery = searchquery.OrderBy(x => x.FirstName);
            var queuedEmails = new PagedList<UserInfo>(searchquery, pageIndex, pageSize);
            return queuedEmails;
        }

        public IPagedList<OrganizationUser> GetAllUsers(string query, int pageIndex, int pageSize, int organizationId = 0,string userType="")
        {
            var spGetOrgUsers = new StoredProc("[sp.OrganizationUser.Get]", typeof(OrganizationUser), typeof(Pagination));
            var p = new System.Data.SqlClient.SqlParameter[6];
            p[0] = new System.Data.SqlClient.SqlParameter("@OrganizationId", organizationId);
            p[1] = new System.Data.SqlClient.SqlParameter("@SearchText", query);
            p[2] = new System.Data.SqlClient.SqlParameter("@PageNumber", pageIndex);
            p[3] = new System.Data.SqlClient.SqlParameter("@PageSize", pageSize);
            p[4] = new System.Data.SqlClient.SqlParameter("@ShowAll", false);
            p[5] = new System.Data.SqlClient.SqlParameter("@UserType", userType);
            var rl = _ppnStoredProcs.ExecSp(spGetOrgUsers, p);
            var tempResult =  rl.ToList<OrganizationUser>();


            var paginationList = rl.ToList<Pagination>();
            Pagination paginationItm = null;
            if (paginationList.Count > 0) { paginationItm = paginationList[0]; }

            var totalcount = pageSize;
            if (paginationItm != null)
                totalcount = paginationItm.TotalRecords;
            var result = new PagedList<OrganizationUser>(tempResult, pageIndex-1, pageSize,totalcount);
            return result;
       
        }

        public IList<UserInfo> GetUsersByIds(int[] userIds)
        {
            if (userIds == null || userIds.Length == 0)
                return new List<UserInfo>();

            var query = from qe in _repository.Queryable()
                        where userIds.Contains(qe.UserId)
                        select qe;
            var queuedEmails = query.ToList();
            //sort by passed identifiers
            var sortedUsers = new List<UserInfo>();
            foreach (var id in userIds)
            {
                var item = queuedEmails.Find(x => x.UserId == id);
                if (item != null)
                    sortedUsers.Add(item);
            }
            return sortedUsers;
        }

        public string GetUserEditionCategory(string userName)
        {
            var value = string.Empty;
            var user = _repository.Query(x => x.UserName == userName && x.DeletedDate == null).Include(x => x.EditionCategory).Select().SingleOrDefault();
            if (user != null)
            {
                value = user.EditionCategory.EditionCategoryName;
            }
            return value;
        }

        public OrganizationActiveUsersDetails GetTotalActiveUsersDetails()
        {
            var result = new OrganizationActiveUsersDetails();
            result.TotalActiveUsers = _repository.Query(x => x.DeletedDate == null).Select().Count();
            result.TotalActivePlayers = _repository.Query(x => x.EditionCategoryId == 1 && x.DeletedDate == null).Select().Count();
            result.TotalPlayersInDB = _repository.Query(x => x.EditionCategoryId == 1).Select().Count();       //Including Deleted Accounts
            result.TotalActiveCoaches = _repository.Query(x => x.EditionCategoryId == 2 && x.DeletedDate == null).Select().Count(); 
            result.TotalCoachesInDB = _repository.Query(x => x.EditionCategoryId == 2).Select().Count();       //Including Deleted Accounts
            result.TotalActiveParents = _repository.Query(x => x.EditionCategoryId == 3 && x.DeletedDate == null).Select().Count();
            result.TotalParentsInDB = _repository.Query(x => x.EditionCategoryId == 3).Select().Count();     // Including Deleted Accounts
            result.GrandTotalOfAllUsers = _repository.Query(x => x.UserId > 0).Select().Count();               //All types of accounts in DB including deleted

            var dateOfSixMonthsAgo = DateTime.Now.AddMonths(-6);

            result.TotalActiveUsersInLastSixMonths = _repository.Query(x => x.DeletedDate == null && x.LastLogin >= dateOfSixMonthsAgo).Select().Count();
            result.TotalActivePlayersInLastSixMonths = _repository.Query(x => x.EditionCategoryId == 1 && x.DeletedDate == null && x.LastLogin >= dateOfSixMonthsAgo).Select().Count();
            result.TotalActiveCoachesInLastSixMonths = _repository.Query(x => x.EditionCategoryId == 2 && x.DeletedDate == null && x.LastLogin >= dateOfSixMonthsAgo).Select().Count();
            result.TotalActiveParentsInLastSixMonths = _repository.Query(x => x.EditionCategoryId == 3 && x.DeletedDate == null && x.LastLogin >= dateOfSixMonthsAgo).Select().Count();

            return result;
        }

        public DailyActiveUsers GetDailyActiveUsersLog()
        {
            var result = new DailyActiveUsers();

            result.ActivePlayers = _repository.Query(x => x.EditionCategoryId == 1 && x.DeletedDate == null && x.LastLogin >= DateTime.UtcNow.Date).Select().Count();
            result.ActiveCoaches = _repository.Query(x => x.EditionCategoryId == 2 && x.DeletedDate == null && x.LastLogin >= DateTime.UtcNow.Date).Select().Count();
            result.ActiveParents = _repository.Query(x => x.EditionCategoryId == 3 && x.DeletedDate == null && x.LastLogin >= DateTime.UtcNow.Date).Select().Count();
            result.LogDate = DateTime.UtcNow.Date;
            result.ActiveUsersInDay = result.ActivePlayers + result.ActiveCoaches + result.ActiveParents;
            return result;
        }

        public void CheckAllowEditPlayerProfile(ref CheckAllowEditPlayerProfileInputModel model)
        {
            var sp = new StoredProc<CheckAllowEditPlayerProfileInputModel>().HasName("[sp.CheckAllowEditPlayerProfile]");
             _ppnStoredProcs.ExecSp(sp, model);
        }
    }
}
