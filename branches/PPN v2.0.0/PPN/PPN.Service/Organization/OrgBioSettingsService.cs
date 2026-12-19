using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.Linq;
using CodeFirstStoredProcs;
using PPN.Entities;
using PPN.Entities.StoredProcedures.Models;
using PPN.Entities.StoredProcedures.Models.Lookup;
using PPN.Entities.StoredProcedures.Models.Org;

namespace PPN.Service.Organization
{
    public interface IOrgBioSettingsService
    {
        OrgBioSettingsModel GetOrgBioSettings(int orgBioSettingsId, int bioCategoryId, int playingCatId, int orgId, int sportsId, bool isActive);
        bool SaveOrgBioSettings(List<OrgBioSettings_Update> modelList);
        void GetTeamStatistics(ref string lookupJson, int playingCatId, int userId);
        bool SaveTeamStatistics(List<OrgStatTypes_Update> models);
        IEnumerable<OrgEligibilityEntModel> GetOrgEligibilitySettings(int organizationId, int userId);
        void SaveOrgEligibility(string xmlModel, int organizationId, int userId, DateTime? createdDate);
        IEnumerable<TrackerViewEntModel> GetOrgTrackerViewSettings(int organizationId, int userId);
        void SaveOrgTrackerView(string xmlModel, int organizationId, int userId, DateTime? createdDate);
        TournamentComboSettingsEntModel GetTournamentSetings(int organizationId, int sportsId);
        IEnumerable<GameRosterApproval> GetRosterApprovalPersons(int organizationId);
        void SaveRosterApprovals(int organizationId, int userId, string approvalXml, ref string msgType, ref string msgText);
        void SaveTournamentSettings(TournamentComboSettingsEntModel_Update tournamentGameSettings);
        IEnumerable<PlayingCategoryEntModel> GetPlayingCategories(int organizationId, int sportsId, int userId);
        void ApplyPlayingCategory(int organizationId, int playingCategoryId, bool apply, int userId, ref string msgType, ref string msgText);
        IEnumerable<NotifSettings> GetNotifSettings(int organizationId, int userId);
        IEnumerable<OrgSponsorEntModel> GetOrgSponsers(int organizationId, int userId, int pageNumber, int showDeleted, int pageSize, int showAll, int orgSponsorId = 0);
        void SaveNotifSettings(int organizationId, int userId, string settingXml, ref string msgType, ref string msgText);
        bool CheckIfPlayingCatIsOverridden(int playingCategoryId, int userId, ref string msgType, ref string msgText);
        OrgManagementSettingsEntModel GetOrgManagementSettings(int organizationId, int userId);
        void SaveOrgManagementSettings(int organizationId, int userId, int maxTeamCoaching, DateTime updatedDate, ref string msgType, ref string msgText);

        void OrgEvaluationScoreSettingsUpdate(OrgEvaluationScoreSettingsUpdate model, int userId, ref string msgType, ref string msgText);
        object OrgEvaluationScoreSettingGet(int? orgId, int userId);
        List<OrgEvaluationScoreColorModel> OrgEvaluationScoreSettingOnlyColorsGet(int? orgId, int userId);

    }

    public class OrgBioSettingsService : IOrgBioSettingsService
    {
        private readonly PPNContextSp _ppnStoredProcs;

        public OrgBioSettingsService()
        {
            _ppnStoredProcs = new PPNContextSp();
        }

        private readonly StoredProc<OrgBioSettings_GetInput> _orgBioSettings = new StoredProc<OrgBioSettings_GetInput>(typeof(OrgBioSettings), typeof(BioMeasurementMapDBModel), typeof(Pagination)).HasName("[sp.OrgBioSettings.Get]");
        private readonly StoredProc<OrgBioSettings_Update> _spSaveOrgBioSettings = new StoredProc<OrgBioSettings_Update>().HasName("[sp.OrgBioSettings.Update]");
        private readonly StoredProc _spGetTeamStatistics = new StoredProc("[sp.OrgStatType.Get]");
        private readonly StoredProc<OrgStatTypes_Update> _spSaveTeamStatistics = new StoredProc<OrgStatTypes_Update>().HasName("[sp.OrgStatType.Update]");
        private readonly StoredProc _spOrgEligibilitySettings = new StoredProc("[sp.OrgPlayerEligibilitySettings.Get]", typeof(OrgEligibilityEntModel));
        private readonly StoredProc _spOrgTrackerViewSettings = new StoredProc("[sp.OrgPlayerTrackerViewSettings.Get]", typeof(TrackerViewEntModel));
        private readonly StoredProc<OrgEligibilityEntModel_Update> _spOrgEligibilityUpdate = new StoredProc<OrgEligibilityEntModel_Update>().HasName("[sp.OrgPlayerEligibilitySettings.Update]");
        private readonly StoredProc<OrgTrackerViewEntModel_Update> _spOrgTrackerViewUpdate = new StoredProc<OrgTrackerViewEntModel_Update>().HasName("[sp.OrgPlayerTrackerViewSettings.Update]");
        private readonly StoredProc _spTournamentSettings = new StoredProc("[sp.TournamentSettings.Get]", typeof(TournamentSettingsEntModel), typeof(TournamentPlayerSettingsEntModel));
        private readonly StoredProc<TournamentComboSettingsEntModel_Update> _spTournamentSettingsUpdate = new StoredProc<TournamentComboSettingsEntModel_Update>().HasName("[sp.TournamentSettings.Update]");
        private readonly StoredProc _spRosterApprovalsGet = new StoredProc("[sp.OrgGameRosterApproval.Get]", typeof(GameRosterApproval));
        private readonly StoredProc<GameRosterApprovalEntModel_Update> _spRosterApprovalsSave = new StoredProc<GameRosterApprovalEntModel_Update>().HasName("[sp.OrgGameRosterApproval.Update]");
        private readonly StoredProc _spGetPlayingCategory = new StoredProc("[sp.PlayingCategory.Get]", typeof(PlayingCategoryEntModel));
        private readonly StoredProc _spApplyPlayingCategory = new StoredProc("[sp.ApplyPlayingCatSettings]");
        private readonly StoredProc _spGetNotifSettings = new StoredProc("[sp.OrgNotificationSettings.Get]", typeof(NotifSettings));
        private readonly StoredProc<NotifSettingsEntModel_Update> _spSaveNotifSettings = new StoredProc<NotifSettingsEntModel_Update>().HasName("[sp.OrgNotificationSettings.Update]");
        private readonly StoredProc _spGetOrgSponser = new StoredProc("[sp.OrgSponsor.Get]", typeof(OrgSponsorEntModel));
        private readonly StoredProc _spCheckPlayingCatIsOverridden = new StoredProc("[sp.PlayingCategory.IsOverridden]");
        private readonly StoredProc _spGetOrgManagementSettings = new StoredProc("[sp.OrgManagementSettings.Get]", typeof(OrgManagementSettingsEntModel));
        private readonly StoredProc<OrgManagementSettingsEntModel_Update> _spSaveOrgManagementSettings = new StoredProc<OrgManagementSettingsEntModel_Update>().HasName("[sp.OrgManagementSettings.Update]");

        public OrgBioSettingsModel GetOrgBioSettings(int orgBioSettingsId, int bioCategoryId, int playingCatId, int orgId, int sportsId, bool isActive)
        {
            var inputModel = new OrgBioSettings_GetInput()
                                                    {
                                                        IsActive = isActive,
                                                        OrganizationId = orgId,
                                                        OrgBioSettingId = orgBioSettingsId,
                                                        PlayingCategoryId = playingCatId,
                                                        SportsId = sportsId
                                                    };
            var rl = _ppnStoredProcs.ExecSp<OrgBioSettings_GetInput>(_orgBioSettings, inputModel);

            var result = new OrgBioSettingsModel()
            {
                OrgBioSettings = rl.ToList<OrgBioSettings>(),
                BioMeasurementModel = new List<BioMeasurementModel>()
            };
            var bioMeasurementDbModel = rl.ToList<BioMeasurementMapDBModel>();

            var distinctCategories = bioMeasurementDbModel.Select(x => x.BioCategoryId).Distinct().ToList();

            foreach (var category in distinctCategories)
            {
                BioMeasurementModel model = new BioMeasurementModel
                {
                    BioCategoryId = category,
                    MeasurementUnits =bioMeasurementDbModel.Where(x => x.BioCategoryId == category)
                            .Select(x => new MySelectModel() {Id = x.MeasurementUnitId, Value = x.ShortName})
                            .ToList()
                };
                result.BioMeasurementModel.Add(model);
            }

            return result;
        }

        public bool SaveOrgBioSettings(List<OrgBioSettings_Update> modelList)
        {
            var dbUpdateSuccess = true;
            //_ppnStoredProcs.Database.CurrentTransaction.UnderlyingTransaction.Connection.
            //_ppnStoredProcs.Database.BeginTransaction();
            foreach (var model in modelList)
            {
                _ppnStoredProcs.ExecSp<OrgBioSettings_Update>(_spSaveOrgBioSettings, model);
                if (model.MsgType != "OK")
                {
                    //_ppnStoredProcs.Database.CurrentTransaction.Rollback();
                    dbUpdateSuccess = false;
                    break;
                }
            }
            if (dbUpdateSuccess)
            {
                //_ppnStoredProcs.Database.CurrentTransaction.Commit();
            }
            return dbUpdateSuccess;
        }
        public void GetTeamStatistics(ref string lookupJson, int playingCatId, int userId)
        {
            if (lookupJson == null) throw new ArgumentNullException("lookupJson");
            var p = new SqlParameter[3];

            p[0] = new SqlParameter("@PlayingCategoryId", playingCatId);
            p[1] = new SqlParameter("@UserId", userId);
            p[2] = new SqlParameter("@LookupJSON", SqlDbType.VarChar, 8000)
            {
                Direction = ParameterDirection.Output
            };

            _ppnStoredProcs.ExecSp(_spGetTeamStatistics, p);
            lookupJson = p[2].Value.ToString();
        }

        public bool SaveTeamStatistics(List<OrgStatTypes_Update> modelList)
        {
            var dbUpdateSuccess = true;
            //_ppnStoredProcs.Database.CurrentTransaction.UnderlyingTransaction.Connection.
            //_ppnStoredProcs.Database.BeginTransaction();
            foreach (var model in modelList)
            {
                _ppnStoredProcs.ExecSp<OrgStatTypes_Update>(_spSaveTeamStatistics, model);
                if (model.MsgType != "OK")
                {
                    //_ppnStoredProcs.Database.CurrentTransaction.Rollback();
                    dbUpdateSuccess = false;
                    break;
                }
            }
            if (dbUpdateSuccess)
            {
                //_ppnStoredProcs.Database.CurrentTransaction.Commit();
            }
            return dbUpdateSuccess;
        }



        public IEnumerable<OrgEligibilityEntModel> GetOrgEligibilitySettings(int organizationId, int userId)
        {
            var p = new SqlParameter[2];
            p[0] = new SqlParameter("@OrganizationId", organizationId);
            p[1] = new SqlParameter("@UserId", userId);

            var rl = _ppnStoredProcs.ExecSp(_spOrgEligibilitySettings, p);
            return rl.ToList<OrgEligibilityEntModel>();
        }

        public IEnumerable<TrackerViewEntModel> GetOrgTrackerViewSettings(int organizationId, int userId)
        {
            var p = new SqlParameter[2];
            p[0] = new SqlParameter("@OrganizationId", organizationId);
            p[1] = new SqlParameter("@UserId", userId);

            var rl = _ppnStoredProcs.ExecSp(_spOrgTrackerViewSettings, p);
            return rl.ToList<TrackerViewEntModel>();
        }

        public void SaveOrgEligibility(string xmlModel, int organizationId, int userId, DateTime? createdDate)
        {
            var eligibilityUpdateModel = new OrgEligibilityEntModel_Update()
                {
                    CreatedDate = createdDate,
                    EligibleXml = xmlModel,
                    OrganizationId = organizationId,
                    UserId = userId
                };
          _ppnStoredProcs.ExecSp(_spOrgEligibilityUpdate, eligibilityUpdateModel);
        }

        public void SaveOrgTrackerView(string xmlModel, int organizationId, int userId, DateTime? createdDate)
        {
            var trackerViewUpdateModel = new OrgTrackerViewEntModel_Update()
            {
                CreatedDate = createdDate,
                TrackerViewXml = xmlModel,
                OrganizationId = organizationId,
                UserId = userId
            };
          _ppnStoredProcs.ExecSp(_spOrgTrackerViewUpdate, trackerViewUpdateModel);
        }

        public TournamentComboSettingsEntModel GetTournamentSetings(int organizationId, int sportsId)
        {
            var p = new SqlParameter[2];
            p[0] = new SqlParameter("@OrganizationId", organizationId);
            p[1] = new SqlParameter("@SportsId", sportsId);
            var rl = _ppnStoredProcs.ExecSp(_spTournamentSettings, p);
            var result = new TournamentComboSettingsEntModel
            {
                TournamentSettingsEntModels = rl.ToList<TournamentSettingsEntModel>(),
                TournamentPlayerSettingsEntModels = rl.ToList<TournamentPlayerSettingsEntModel>()
            };
            return result;
        }

        public void SaveTournamentSettings(TournamentComboSettingsEntModel_Update tournamentGameSettings)
        {

            _ppnStoredProcs.ExecSp(_spTournamentSettingsUpdate, tournamentGameSettings);
        }

        public IEnumerable<GameRosterApproval> GetRosterApprovalPersons(int organizationId)
        {
            var p = new SqlParameter[1];
            p[0] = new SqlParameter("@OrganizationId", organizationId);
            var rl = _ppnStoredProcs.ExecSp(_spRosterApprovalsGet, p);
            var result = rl.ToList<GameRosterApproval>();
            return result;
        }

        public void SaveRosterApprovals(int organizationId, int userId, string approvalXml, ref string msgType, ref string msgText)
        {
           var approval = new GameRosterApprovalEntModel_Update()
                {
                    ApprovalXml = approvalXml,
                    OrganizationId = organizationId,
                    UserId = userId
                };

            _ppnStoredProcs.ExecSp(_spRosterApprovalsSave, approval);
            msgType = approval.MsgType;
            msgText = approval.MsgText;
        }

        public IEnumerable<PlayingCategoryEntModel> GetPlayingCategories(int organizationId, int sportsId, int userId)
        {
            var p = new SqlParameter[5];
            p[0] = new SqlParameter("@OrganizationId", organizationId);
            p[1] = new SqlParameter("@SportsId", sportsId);
            p[2] = new SqlParameter("@UserId", userId);
            p[3] = new SqlParameter("@AgeGroupId", 0);
            p[4] = new SqlParameter("@TeamSkillLevelId", 0);

            var rl = _ppnStoredProcs.ExecSp(_spGetPlayingCategory, p);
            var result = rl.ToList<PlayingCategoryEntModel>();
            return result;
        }

        public void ApplyPlayingCategory(int organizationId, int playingCategoryId, bool apply, int userId, ref string msgType, ref string msgText)
        {
            var p = new SqlParameter[6];
            p[0] = new SqlParameter("@OrganizationId", organizationId);
            p[1] = new SqlParameter("@PlayingCategoryId", playingCategoryId);
            p[2] = new SqlParameter("@Apply", apply);
            p[3] = new SqlParameter("@UserId", userId);
            p[4] = new SqlParameter("@MsgType", SqlDbType.VarChar, 8000)
            {
                Direction = ParameterDirection.Output
            };
            p[5] = new SqlParameter("@MsgText", SqlDbType.VarChar, 8000)
            {
                Direction = ParameterDirection.Output
            };

            _ppnStoredProcs.ExecSp(_spApplyPlayingCategory, p);
            msgType = p[4].Value.ToString();
            msgText = p[5].Value.ToString();
        }

        public IEnumerable<NotifSettings> GetNotifSettings(int organizationId, int userId)
        {
            var p = new SqlParameter[2];
            p[0] = new SqlParameter("@OrganizationId", organizationId);
            p[1] = new SqlParameter("@UserId", userId);

            var rl = _ppnStoredProcs.ExecSp(_spGetNotifSettings, p);
            var result = rl.ToList<NotifSettings>();
            return result;
        }

        public void SaveNotifSettings(int organizationId, int userId, string settingXml, ref string msgType, ref string msgText)
        {
            var settings = new NotifSettingsEntModel_Update()
            {
                SettingXml = settingXml,
                OrganizationId = organizationId,
                UserId = userId
            };

            _ppnStoredProcs.ExecSp(_spSaveNotifSettings, settings);

            msgType = settings.MsgType;
            msgText = settings.MsgText;
        }

        public IEnumerable<OrgSponsorEntModel> GetOrgSponsers(int organizationId, int userId, int pageNumber, int showDeleted, int pageSize, int showAll, int orgSponsorId = 0)
        {
            var p = new SqlParameter[7];
            p[0] = new SqlParameter("@OrganizationId", organizationId);
            p[1] = new SqlParameter("@UserId", userId);
            p[2] = new SqlParameter("@PageNumber", pageNumber);
            p[3] = new SqlParameter("@ShowDeleted", showDeleted);
            p[4] = new SqlParameter("@PageSize", pageSize);
            p[5] = new SqlParameter("@ShowAll", showAll);
            p[6] = new SqlParameter("@OrgSponsorId", orgSponsorId);

            var rl = _ppnStoredProcs.ExecSp(_spGetOrgSponser, p);
            var result = rl.ToList<OrgSponsorEntModel>();
            return result;
        }

        public bool CheckIfPlayingCatIsOverridden(int playingCategoryId, int userId, ref string msgType, ref string msgText)
        {
            var p = new SqlParameter[5];
            p[0] = new SqlParameter("@PlayingCategoryId", playingCategoryId);
            p[1] = new SqlParameter("@UserId", userId);
            p[2] = new SqlParameter("@MsgType", SqlDbType.VarChar, 8000)
            {
                Direction = ParameterDirection.Output
            };
            p[3] = new SqlParameter("@MsgText", SqlDbType.VarChar, 8000)
            {
                Direction = ParameterDirection.Output
            };
            p[4] = new SqlParameter("@IsOverridden", SqlDbType.Bit)
            {
                Direction = ParameterDirection.Output
            };

            _ppnStoredProcs.ExecSp(_spCheckPlayingCatIsOverridden, p);
            msgType = p[2].Value.ToString();
            msgText = p[3].Value.ToString();
            var res = Convert.ToBoolean(p[4].Value);
            return res;
        }

        public OrgManagementSettingsEntModel GetOrgManagementSettings(int organizationId, int userId)
        {
            var p = new SqlParameter[2];
            p[0] = new SqlParameter("@OrganizationId", organizationId);
            p[1] = new SqlParameter("@UserId", userId);

            var rl = _ppnStoredProcs.ExecSp(_spGetOrgManagementSettings, p);
            var result = rl.ToList<OrgManagementSettingsEntModel>().FirstOrDefault();
            return result;
        }

        public void SaveOrgManagementSettings(int organizationId, int userId, int maxTeamCoaching, DateTime updatedDate, ref string msgType, ref string msgText)
        {
            var paramObj = new OrgManagementSettingsEntModel_Update()
                            {
                                MaxTeamCoaching = maxTeamCoaching,
                                MsgText = msgText,
                                MsgType = msgType,
                                OrganizationId = organizationId,
                                UpdatedDate = updatedDate,
                                UserId = userId
                            };

            var rl = _ppnStoredProcs.ExecSp(_spSaveOrgManagementSettings, paramObj);
            msgType = paramObj.MsgType;
            msgText = paramObj.MsgText;
        }

        public void OrgEvaluationScoreSettingsUpdate(OrgEvaluationScoreSettingsUpdate model, int userId, ref string msgType,ref string msgText)
        {
            var p = new SqlParameter[9];
            p[0] = new SqlParameter("@ActionType", "UPDATE");
            p[1] = new SqlParameter("@BestScore", model.BestScore);
            p[2] = new SqlParameter("@WorstScore", model.WorstScore);
            p[3] = new SqlParameter("@ScoreColorXML", model.ScoreColorXML);
            p[4] = new SqlParameter("@OrganizationId", model.OrganizationId);
            p[5] = new SqlParameter("@RequestingUserId", userId);
            p[6] = new SqlParameter("@MsgType", SqlDbType.VarChar, 10);
            p[7] = new SqlParameter("@MsgText", SqlDbType.VarChar, 100);
            p[8] = new SqlParameter("@UseColorCode", model.UseColorCode);
            p[6].Direction = ParameterDirection.Output;
            p[7].Direction = ParameterDirection.Output;
            var sp = new StoredProc("[sp.OrgEvaluationScoreSettings.update]", typeof(OrgManagementSettingsEntModel));
            _ppnStoredProcs.ExecSp(sp, p);
            msgType = p[6].Value.ToString();
            msgText = p[7].Value.ToString();
        }
        public object OrgEvaluationScoreSettingGet(int? orgId, int userId)
        {
            var p = new SqlParameter[2];
            p[0] = new SqlParameter("@OrganizationId", orgId ?? 0);
            p[1] = new SqlParameter("@RequestingUserId", userId);
            var sp = new StoredProc("[sp.OrgEvaluationScoreSettings.get]", typeof(OrgEvaluationScoreBestWorstModel), typeof(OrgEvaluationScoreColorModel));
            var rl = _ppnStoredProcs.ExecSp(sp, p);
            var orgEvaluationScoreBestWorstModel = rl.ToList<OrgEvaluationScoreBestWorstModel>();
            OrgEvaluationScoreBestWorstModel orgEvaluationScoreBestWorstModelItem = null;
            if (orgEvaluationScoreBestWorstModel.Count > 0) { orgEvaluationScoreBestWorstModelItem = orgEvaluationScoreBestWorstModel[0]; }
            var result = new {EvaluationScore = orgEvaluationScoreBestWorstModelItem, ScoreColorList = rl.ToList<OrgEvaluationScoreColorModel>() };
            return result;
        }

        public List<OrgEvaluationScoreColorModel> OrgEvaluationScoreSettingOnlyColorsGet(int? orgId, int userId)
        {
            var p = new SqlParameter[2];
            p[0] = new SqlParameter("@OrganizationId", orgId ?? 0);
            p[1] = new SqlParameter("@RequestingUserId", userId);
            var sp = new StoredProc("[sp.OrgEvaluationScoreSettings.get]", typeof(OrgEvaluationScoreBestWorstModel), typeof(OrgEvaluationScoreColorModel));
            var rl = _ppnStoredProcs.ExecSp(sp, p);
            var result = rl.ToList<OrgEvaluationScoreColorModel>() ;
            return result;
        }
    }
}
