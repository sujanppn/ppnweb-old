using System.Data.SqlClient;
using System.Linq;
using CodeFirstStoredProcs;
using PPN.Entities;
using PPN.Entities.Models.User;
using PPN.Entities.StoredProcedures.Models.Lookup;
using PPN.Entities.StoredProcedures.Models.User;
using Repository.Pattern.Repositories;
using Service.Pattern;

namespace PPN.Service.User
{
    public interface IBhagService : IService<Bhag>
    {
    }

    public class BhagService : Service<Bhag>, IBhagService
    {
        public BhagService(IRepositoryAsync<Bhag> repository)
            : base(repository)
        {
        }
    }

    public interface IBhagMilestoneService : IService<BhagMilestone>
    {
    }

    public class BhagMilestoneService : Service<BhagMilestone>, IBhagMilestoneService
    {
        public BhagMilestoneService(IRepositoryAsync<BhagMilestone> repository)
            : base(repository)
        {
        }
    }


    public interface IGoalService
    {
        void Update(ref GoalInputModel model);
        GoalDetailModel Get(int id, int requestingUserId);

        GoalPagination GetGoals(GoalPaginationInputModel model);

        void UpdateMeasuremet(ref GoalMeasurementInputModel model);

        GoalMeasurementPagination GetGoalMeasuremet(GoalMeasurementPaginationInputModel model);

    }
    public class GoalService : IGoalService
    {
        private readonly PPNContextSp _ppnStoredProcs;
        public GoalService()
        {
            _ppnStoredProcs = new PPNContextSp();
        }

        public void Update(ref GoalInputModel model)
        {
            var sp = new StoredProc<GoalInputModel>().HasName("[GO.GOPlayerGoal.Update]");
            _ppnStoredProcs.ExecSp(sp, model);
        }

        public GoalDetailModel Get(int id, int requestingUserId)
        {
            var sp = new StoredProc("[GO.GOPlayerGoal.Get]", typeof(GoalDetailModel));
            var p = new SqlParameter[2];
            p[0] = new SqlParameter("@PlayerGoalId", id);
            p[1] = new SqlParameter("@RequestingUserId", requestingUserId);
            var rl = _ppnStoredProcs.ExecSp(sp, p);
            var data = rl.ToList<GoalDetailModel>().FirstOrDefault();
            return data;
        }

        public GoalPagination GetGoals(GoalPaginationInputModel model)
        {

            var sp = new StoredProc<GoalPaginationInputModel>(typeof(GoalDetailModel), typeof(Pagination)).HasName("[GO.GOPlayerGoal.Get]");
            var rl = _ppnStoredProcs.ExecSp(sp, model);
            var paginationList = rl.ToList<Pagination>();
            Pagination paginationItm = null;
            if (paginationList.Count > 0) { paginationItm = paginationList[0]; }
            var data = new GoalPagination
            {
                Goals = rl.ToList<GoalDetailModel>(),
                Pagination = paginationItm
            };
            return data;


        }

        public void UpdateMeasuremet(ref GoalMeasurementInputModel model)
        {
            var sp = new StoredProc<GoalMeasurementInputModel>().HasName("[GO.GOPlayerGoalMeasurement.Update]");
            _ppnStoredProcs.ExecSp(sp, model);
        }

        public GoalMeasurementPagination GetGoalMeasuremet(GoalMeasurementPaginationInputModel model)
        {
            var sp = new StoredProc<GoalMeasurementPaginationInputModel>(typeof(GoalMeasurementDetailModel), typeof(Pagination)).HasName("[GO.GOPlayerGoalMeasurement.Get]");
            var rl = _ppnStoredProcs.ExecSp(sp, model);
            var paginationList = rl.ToList<Pagination>();
            Pagination paginationItm = null;
            if (paginationList.Count > 0) { paginationItm = paginationList[0]; }
            var data = new GoalMeasurementPagination
            {
                GoalMeasurement = rl.ToList<GoalMeasurementDetailModel>(),
                Pagination = paginationItm
            };
            return data;
        }
    }

   

}