using CodeFirstStoredProcs;
using PPN.Entities;
using PPN.Entities.StoredProcedures.Models.Scheduler;
using System;
using System.Collections.Generic;
using System.Data.SqlClient;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace PPN.Service.Scheduler
{
    public interface ILocationService
    {
        List<LocationModel> GetLocations(long orgId, string searchText, bool showAllLocation);

        LocationModel GetLocationByLocationId(long locationId, int requestingUserId, bool replaceFee);
        

        void SaveLocation(ref LocationSaveInputModel model);

        void DeleteLocation(ref LocationDeleteModel model);
        List<OrgEventLocationList> GetOrgEventLocationList(int organizationId, int userId);

    }
    public class LocationService : ILocationService
    {
        private readonly PPNContextSp _ppnStoredProcs;

        public LocationService()
        {
            _ppnStoredProcs = new PPNContextSp();
        }
        public List<LocationModel> GetLocations(long orgId, string searchText, bool showAllLocation)
        {
            StoredProc sp_getLocation = new StoredProc("[sp.Locations.Get]", typeof(LocationModel));
            var p = new SqlParameter[3];
            p[0] = new SqlParameter("OrganizationId", orgId);
            p[1] = new SqlParameter("SearchText", searchText);
            p[2] = new SqlParameter("ShowAllLocation", showAllLocation);
            var data = _ppnStoredProcs.ExecSp(sp_getLocation, p);
            return data.ToList<LocationModel>();
        }

        public LocationModel GetLocationByLocationId(long locationId, int requestingUserId, bool replaceFee)
        {
            StoredProc sp_getLocation = new StoredProc("[sp.Location.GetByLocationId]", typeof(LocationModel));
            var p = new SqlParameter[3];
            p[0] = new SqlParameter("Lid", locationId);
            p[1] = new SqlParameter("RequestingUserId", requestingUserId);
            p[2] = new SqlParameter("ReplaceFee", replaceFee);
            var rl = _ppnStoredProcs.ExecSp(sp_getLocation, p);
            var data = rl.ToList<LocationModel>().FirstOrDefault(); //con error
            return data;           

        }
        
        public void SaveLocation(ref LocationSaveInputModel model)
        {
            var spSaveLocation = new StoredProc<LocationSaveInputModel>().HasName("[sp.Location.Update]");
            _ppnStoredProcs.ExecSp(spSaveLocation, model);

        }

        public void DeleteLocation(ref LocationDeleteModel model)
        {
            var spDeleteLocation = new StoredProc<LocationDeleteModel>().HasName("[sp.Location.Update]");
            _ppnStoredProcs.ExecSp(spDeleteLocation, model);
        }

        public List<OrgEventLocationList> GetOrgEventLocationList(int organizationId, int userId)
        {
            var sp = new StoredProc("[sp.OrgEventLocation.Get]", typeof(OrgEventLocationList));
            System.Data.SqlClient.SqlParameter[] p = new System.Data.SqlClient.SqlParameter[2];
            p[0] = new System.Data.SqlClient.SqlParameter("@OrganizationId", organizationId);
            p[1] = new System.Data.SqlClient.SqlParameter("@RequestingUserId", userId);
            var rl = _ppnStoredProcs.ExecSp(sp, p);
            return rl.ToList<OrgEventLocationList>();
        }
    }
}
