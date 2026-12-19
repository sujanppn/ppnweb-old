using PPN.Web.Helper;
using System.Web;
using System.Web.Configuration;
using System.Web.Optimization;

namespace PPN.Web
{
    public class BundleConfig
    {
        // For more information on bundling, visit http://go.microsoft.com/fwlink/?LinkId=301862
        public static void RegisterBundles(BundleCollection bundles)
        {

            var webLayoutCssV2 = new string[]
            {
               "~/WebContent/assets/css/bootstrap.min.css",
               "~/WebContent/assets/css/font-awesome.min.css",
               "~/landing/js/vendor/wow/css/animate.min.css",
               "~/landing/css/main.css"

            };

            var WebLayoutJsV2 = new string[]
            {
                "~/WebContent/js/jquery.js",
                "~/Scripts/angular.min.js",
                "~/WebContent/js/bootstrap.min.js",
                "~/Content/js/moment.min.js",
                "~/Components/Common/GlobalFunctions.js",
                "~/landing/js/jquery.nicescroll.js",
                "~/landing/js/vendor/wow/js/wow.min.js",
                "~/landing/js/vendor/jquery.carouFredSel-6.2.1-packed.js",
                "~/landing/js/vendor/jquery.mousewheel.min.js",
                "~/landing/js/vendor/jquery.touchSwipe.min.js",
                "~/landing/js/main.js"
            };

            //********* _LayoutWebSPAV2 **********//
            bundles.Add(new StyleBundle("~/bundles/webLayoutCssV2").Include(webLayoutCssV2));
            bundles.Add(new ScriptBundle("~/bundles/WebLayoutJsV2").Include(WebLayoutJsV2));

            var webLayoutCss = new string[]
            {
               "~/WebContent/assets/css/bootstrap.min.css",
               "~/WebContent/assets/css/font-awesome.min.css",
               "~/WebContent/assets/css/animate.min.css",
               "~/WebContent/assets/css/owl.carousel.css",
               "~/WebContent/assets/css/owl.transitions.css",
               "~/WebContent/assets/WebCss/main.css",
               "~/WebContent/assets/WebCss/quick-fixes.css",
               "~/WebContent/demo/animate-custom.css"
            };

            var WebLayoutJs = new string[]
            {
                "~/WebContent/js/jquery.js",
                "~/Scripts/angular.min.js",
                "~/WebContent/js/bootstrap.min.js",
                "~/Content/js/moment.min.js",
                "~/Components/Common/GlobalFunctions.js",
                "~/WebContent/assets/js/owl.carousel.min.js",
                "~/WebContent/assets/js/mousescroll.js",
                "~/WebContent/assets/js/smoothscroll.js",
                "~/WebContent/assets/js/jquery.prettyPhoto.js",
                "~/WebContent/assets/js/jquery.isotope.min.js",
                "~/WebContent/assets/js/jquery.inview.min.js",
                "~/WebContent/assets/js/wow.min.js",
                "~/WebContent/assets/js/main.js",
                "~/Content/angular-strap/modules/dimensions.min.js",
                "~/Content/angular-strap/modules/parse-options.min.js",
                "~/Content/angular-strap/modules/tooltip.min.js",
                "~/Content/angular-strap/modules/select.min.js",
                "~/Scripts/angular-sanitize.min.js"
            };

            var WebLayoutAppJs = new string[]
            {
                "~/AngularApp/src/Web/WebLayout/HomeContactusApp.js",
                "~/AngularApp/src/Web/WebLayout/WebLayoutApp.js"
            };

            var accountLayoutCss = new string[]
            {
                "~/WebContent/assets/css/bootstrap.min.css",
                "~/Content/angular-inform/angular-inform.min.css",
                "~/WebContent/assets/css/font-awesome.min.css",
                "~/Content/block-ui/Content/angular-block-ui.css",
                "~/WebContent/assets/WebCss/main.css",
                "~/WebContent/assets/WebCss/quick-fixes.css",
               "~/Content/angular-datepicker-master/angular-datepicker.min.css"
            };

            var accountLayoutJs = new string[]
            {
                "~/WebContent/js/jquery.js",
                "~/Scripts/angular.min.js",
                "~/WebContent/js/bootstrap.min.js",
                "~/Content/js/moment.min.js",
                "~/Components/Common/GlobalFunctions.js",
                "~/Scripts/angular-route.js",
                "~/Scripts/angular-sanitize.min.js",
                "~/Scripts/angular-block-ui.js",
                "~/Content/fileupload/angular-file-upload.js",
                "~/Content/angular-inform/angular-animate.min.js",
                "~/Content/angular-inform/angular-inform.js",
                "~/Content/angular-inform/angular-showdown.js",
                "~/Content/angular-select/angular-bootstrap-select.min.js",
                "~/Components/Common/angular-common.js",
                "~/Content/angular-datepicker-master/angular-datepicker.min.js",
                "~/Content/moment-timezone-with-data/moment-timezone-with-data.min.js"
            };

            var accountAppJs = new string[]
            {
                "~/AngularApp/src/Account/app.js",
                "~/AngularApp/src/Account/config.route.js",
                "~/AngularApp/src/Account/controller/LoginCtrl.js",
                "~/AngularApp/src/Account/controller/LoginV2Ctrl.js",
                "~/AngularApp/src/Account/controller/RegisterFormWizard.js",
                "~/AngularApp/src/Account/controller/RegisterFormWizardV2.js",
                "~/AngularApp/src/Account/controller/ForgotPwdCtrl.js",
                "~/AngularApp/src/Account/controller/ResendVerificationLinkCtrl.js",
                "~/AngularApp/src/Account/controller/JoinGroupCtrl.js",
                "~/AngularApp/src/Account/controller/ParentRegisterCtrl.js",
                "~/AngularApp/src/Account/controller/UnverifiedPlayerRegisterCtrl.js"
            };

            var commonPlayerJs = new string[]
            {
                "~/Content/assets/kendo_new_new/jquery-1.9.1.min.js",
                "~/Scripts/angular.min.js",
                "~/Scripts/jquery.signalR-2.2.0.min.js",
                "~/Content/assets/kendo_new_new/jszip.min.js",
                "~/Content/assets/kendo_new_new/kendo.all.min.js",
                //"~/Content/assets/kendo_new_new/kendo.web.min.js",
                "~/Scripts/kendojs/timezone-1.0.4.min.js",
                "~/Content/assets/js/plugins/jquery-ui.min.js",
                "~/Content/js/moment.min.js",
                "~/Scripts/angular-block-ui.js",
                "~/Content/angular-multiselect/angular-multi-select.js",
                "~/Components/Common/GlobalFunctions.js",
                "~/Content/enscroll/enscroll-0.6.1.min.js",
                "~/Content/smart-menu-bootstrap/jquery.smartmenus.js",
                "~/Content/smart-menu-bootstrap/jquery.smartmenus.bootstrap.min.js",
                "~/Content/assets/kendo_new_new/pako_deflate.min.js"
            };

            var commonParentJs = new string[]
            {
                "~/Content/assets/kendo_new_new/jquery-1.9.1.min.js",
                "~/Scripts/angular.min.js",
                "~/Scripts/jquery.signalR-2.2.0.min.js",
                "~/Content/assets/kendo_new_new/jszip.min.js",
                "~/Content/assets/kendo_new_new/kendo.all.min.js",
                //"~/Content/assets/kendo_new_new/kendo.web.min.js",
                "~/Scripts/kendojs/timezone-1.0.4.min.js",
                "~/Content/assets/js/plugins/jquery-ui.min.js",
                "~/Content/js/moment.min.js",
                "~/Scripts/angular-block-ui.js",
                "~/Content/angular-multiselect/angular-multi-select.js",
                "~/Components/Common/GlobalFunctions.js",
                "~/Content/enscroll/enscroll-0.6.1.min.js",
                "~/Content/smart-menu-bootstrap/jquery.smartmenus.js",
                "~/Content/smart-menu-bootstrap/jquery.smartmenus.bootstrap.min.js",
                "~/Content/angular-contextmenu/contextMenu.js",
                "~/Content/assets/kendo_new_new/pako_deflate.min.js"
            };

            var playerJs = new string[]
            {
                "~/Content/assets/js/plugins/mwheelIntent.js",
                "~/Content/assets/js/plugins/mousewheel.js",
                "~/Content/assets/js/bootstrap/dropdown.js",
                "~/Content/assets/js/bootstrap/transition.js",
                "~/Content/assets/js/plugins/jquery.knob.js",
                "~/Content/assets/js/bootstrap/modal.js",
                "~/Content/assets/js/plugins/jscrollpane.min.js",
                "~/Content/assets/js/tick.js",
                "~/Content/assets/js/jquery.slimscroll.min.js",
                "~/Content/assets/js/r-js.js",
                "~/Content/assets/js/bootstrap/alert.js",
                "~/Content/js/moment.min.js",
                "~/Content/assets/js/bootstrap/collapse.js",
                "~/Content/footable/footable.all.min.js",
                "~/Scripts/angular-sanitize.min.js",
                "~/Scripts/ng-image-Crop-extended.js",
                "~/Content/fileupload/angular-file-upload.js",
                "~/Content/angular-inform/angular-animate.min.js",
                "~/Content/angular-inform/angular-inform.js",
                "~/Content/angular-inform/angular-showdown.js",
                "~/Scripts/angular-route.js",
                "~/Components/Common/angular-common.js",
                "~/Components/Common/scheduler-common.js",
                "~/Content/angular-strap/modules/button.min.js",
                "~/Content/angular-strap/modules/dimensions.min.js",
                "~/Content/angular-strap/modules/tooltip.min.js",
                "~/Content/angular-moment/angular-moment.min.js",
                "~/Content/angular-knob/angular-knob.js",
                "~/Content/angular-sortable/Sortable.js",
                "~/Content/angular-sortable/ng-sortable.js",
                "~/AngularApp/src/BlackBarNotification/Player/LayoutNotification.js",
                "~/AngularApp/src/BlackBarNotification/Player/SubMenuOfUserBlackbar.js",
                "~/Content/angular-contextmenu/contextMenu.js"
            };

            var playerLayoutCss = new string[]
            {
                "~/Content/assets/css/bootstrap.min.css",
                "~/Content/angular-inform/angular-inform.min.css",
                "~/Content/angular-multiselect/angular-multi-select.css",
                "~/Content/footable/footable.core.min.css",
                "~/Content/enscroll/enscroll.css",
                "~/Content/assets/kendo_new_new/kendo.common-material.min.css",
                "~/Content/assets/kendo_new_new/kendo.material.min.css",
                "~/Content/assets/kendo_new_new/kendo.material.mobile.min.css",
                "~/Content/assets/kendo_new_new/kendo.dataviz.min.css",
                "~/Content/assets/kendo_new_new/kendo.dataviz.material.min.css",
                "~/Content/ngTagsInput/ng-tags-input.min.css",
                "~/Content/ngTagsInput/ng-tags-input.bootstrap.min.css",
                "~/Content/block-ui/Content/angular-block-ui.css",
                "~/Content/assets/css/style.css",
                "~/Content/assets/css/r-dash.css",
                "~/Content/menukolagi/menustyles.css",
                "~/Content/quick-fixes.css",
                "~/WebContent/assets/css/font-awesome.min.css",
                "~/Content/smart-menu-bootstrap/jquery.smartmenus.bootstrap.css",
                "~/Content/smart-menu-bootstrap/jquery.smartmenus.bootstrap.css"

            };

            var playerIndexJs = new string[]
            {
                "~/AngularApp/src/Player/app.js",
                "~/AngularApp/src/Player/config.route.js",

                "~/Content/assets/fancybox/jquery.fancybox.js",
                "~/Content/assets/fancybox/helpers/jquery.fancybox-thumbs.js",
                "~/Content/assets/fancybox/helpers/jquery.fancybox-buttons.js",


                "~/AngularApp/src/CommonUser/controller/CommonMyAgenda.js",
                "~/AngularApp/src/CommonUser/controller/CoachPublicProfileCtrl.js",
                "~/AngularApp/src/CommonUser/controller//PlayerPublicProfile/PlayerPublicProfileCtrl.js",




                "~/AngularApp/src/Player/controller/PlayerPerformanceCenterCtrl.js",
                "~/AngularApp/src/Player/controller/PlayerTickerCtrl.js",
                "~/AngularApp/src/Player/controller/PersonalInformationCtrl.js",
                "~/AngularApp/src/Player/controller/PersonalAddressCtrl.js",
                "~/AngularApp/src/Player/controller/PersonalDocumentsCtrl.js",
                "~/AngularApp/src/Player/controller/FamilyInformationCtrl.js",
                "~/AngularApp/src/Player/controller/SportInformationCtrl.js",
                "~/AngularApp/src/Player/controller/PreviousTeamInformationCtrl.js",
                "~/AngularApp/src/Player/controller/AcademicInformationCtrl.js",
                "~/AngularApp/src/Player/controller/TopTenCollegeUniversityCtrl.js",
                "~/AngularApp/src/Player/controller/ProfessionalInformationCtrl.js",
                "~/AngularApp/src/Player/controller/BasicSettingCtrl.js",
                "~/AngularApp/src/Player/controller/StatisticsCtrl.js",
                "~/AngularApp/src/Player/controller/GoalMgmtCtrl.js",
                "~/AngularApp/src/Player/controller/BHAGCtrl.js",
                "~/AngularApp/src/Player/controller/KPMCtrl.js",

                "~/AngularApp/src/Player/controller/BioMeasurementCtrl.js",
                "~/AngularApp/src/Player/controller/ShowAllNotificationPlayerCtrl.js",
                "~/AngularApp/src/Player/controller/MessagePlayerCtrl.js",
                "~/AngularApp/src/Player/controller/MyTeamPlayerCtrl.js",

                "~/AngularApp/src/CommonUser/controller/ProgramBuilder/ProgramBuilderCtrl.js",
                "~/AngularApp/src/CommonUser/controller/ProgramBuilder/ActivityPreviewCtrl.js",
                "~/AngularApp/src/CommonUser/controller/ProgramBuilder/ProgramPreviewCtrl.js",

                "~/AngularApp/src/Player/controller/JoinEventDetailCtrl.js",
                "~/AngularApp/src/Player/controller/CalendarCtrl.js",
                "~/AngularApp/src/CommonUser/controller/EventUnSubscribe.js",
                //"~/AngularApp/src/CommonUser/controller/ProgramExecuteCtrl.js",
                "~/AngularApp/src/Player/controller/Program/ProgramExecutePlayerCtrl.js",
                "~/AngularApp/src/CommonUser/controller/ProgramEvaluationModule.js",

                "~/AngularApp/src/Player/controller/UniformSettingCtrl.js",
                "~/AngularApp/src/Player/controller/ActivityReportCtrl.js",
                "~/AngularApp/src/Player/controller/PlayerUnsubscribeCtrl.js",

                "~/AngularApp/src/CommonUser/controller/ContractModule.js",
                "~/AngularApp/src/Player/controller/PlayerContractCtrl.js",

                "~/AngularApp/src/CommonUser/controller/Survey/SurveyFormViewerCtrl.js",
                "~/AngularApp/src/CommonUser/controller/Survey/SurveyReportCtrl.js",
                "~/AngularApp/src/CommonUser/controller/Survey/SurveyReportSliderCtrl.js",
                "~/AngularApp/src/CommonUser/controller/Survey/SurveyReportSliderViewByParentCtrl.js",

                "~/AngularApp/src/Player/controller/License/PlayerLicenseManager.js",
                "~/AngularApp/src/Player/controller/License/PlayerBillingCtrl.js",
                "~/AngularApp/src/CommonUser/controller/SearchModule.js",
                "~/AngularApp/src/Player/controller/ConnectionCtrl.js",
                "~/AngularApp/src/CommonUser/controller/OrganizationProfileSliderCtrl.js",
                "~/AngularApp/src/CommonUser/controller/angular-youtube-embed.js",
                "~/AngularApp/src/CommonUser/controller/PlayYoutubeVideoModule.js",
                "~/Content/js/jquery.carouFredSel.js",
                "~/Content/assets/fancybox/helpers/jquery.fancybox-media.js",
                "~/AngularApp/src/CommonUser/controller/ProfileVideoPlayCtrl.js",

                 "~/AngularApp/src/CommonUser/controller/PlayerImageUploadCtrl.js",
                 "~/AngularApp/src/CommonUser/controller/PlayerDocumentUploadCtrl.js",
                 "~/AngularApp/src/CommonUser/controller/PlayerProfileVideoUploadCtrl.js",


                "~/AngularApp/src/CommonUser/controller/PlayerImagePreviewCtrl.js",
                "~/AngularApp/src/Player/controller/OrgMembership/OrgMembershipForPlayer.js",
                "~/AngularApp/src/Player/controller/PlayerChangeAvailableStatusCtrl.js",
                "~/AngularApp/src/Player/controller/OrgMembership/PlayerMembershipPaymentsCtrl.js",
                "~/AngularApp/src/Player/controller/playerActivityLogCtrl.js",
                "~/AngularApp/src/CommonUser/controller/playerActivityLogPrintCtrl.js",
                "~/AngularApp/src/Player/controller/License/PlayerLicenseAddCtrl.js",
                "~/AngularApp/src/Player/controller/License/PlayerLicenseAllCtrl.js",
                "~/AngularApp/src/Player/controller/Reports/EventReportOfPlayerCtrl.js",
                "~/AngularApp/src/Player/controller/ActivityLogEntry/ActivityLogEntryCtrl.js",
                "~/AngularApp/src/Player/Parent/Controller/PlayerParentMapCtrl.js",
                "~/AngularApp/src/Player/controller/MyPatentsCtrl.js",
                "~/AngularApp/src/Player/Parent/Controller/ParentLandPageCtrl.js",
                "~/AngularApp/src/CommonUser/controller/Chat/ChatCtrl.js",
                "~/AngularApp/src/Player/controller/Reports/EvaluationListReportPlayerCtrl.js",
                "~/AngularApp/src/Player/controller/Reports/EvaluationDetailReportPlayerCtrl.js",
                "~/AngularApp/src/CommonUser/controller/HitterHandicap/HitterHandicapCtrl.js",
                "~/AngularApp/src/CommonUser/controller/HitterHandicap/HHReportCtrl.js",
                "~/AngularApp/src/Player/controller/OrgProfile/OrganizationProfileCtrl.js",
                "~/AngularApp/src/CommonUser/controller/PartnerCtrl.js",
                "~/AngularApp/src/Player/controller/LeagueModulePlayer/PlayerLeagueStandingsCtrl.js",
                "~/AngularApp/src/Player/controller/LeagueModulePlayer/PlayerLeaguePlayoffsCtrl.js",
            };

            var commonJs = new string[]
            {
                "~/Content/assets/kendo_new_new/jquery-1.9.1.min.js",
                //"~/Content/assets/js/jquery-1.9.1.js",
                "~/Scripts/angular.min.js",
                "~/Scripts/jquery.signalR-2.2.0.min.js",
                "~/Content/assets/kendo_new_new/jszip.min.js",
                "~/Content/assets/kendo_new_new/kendo.all.min.js",
                //"~/Content/assets/kendo_new_new/kendo.web.min.js",
                "~/Scripts/kendojs/timezone-1.0.4.min.js",
                "~/Content/js/moment.min.js",
                "~/Scripts/angular-block-ui.js",
                "~/Components/Common/GlobalFunctions.js",
                "~/Content/enscroll/enscroll-0.6.1.min.js",
                "~/Content/menukolagi/menuscript.js",
                "~/Scripts/angular-route.js",
                "~/Content/smart-menu-bootstrap/jquery.smartmenus.js",
                "~/Content/smart-menu-bootstrap/jquery.smartmenus.bootstrap.min.js",
                "~/Content/assets/kendo_new_new/pako_deflate.min.js"
            };

            var publicProfileCommonJs = new string[]
            {
                "~/Content/assets/kendo_new_new/jquery-1.9.1.min.js",
                "~/Scripts/angular.min.js",
               // "~/Scripts/jquery.signalR-2.2.0.min.js",
               "~/Content/assets/kendo_new_new/kendo.all.min.js",
               // "~/Scripts/kendojs/timezone-1.0.4.min.js",
                "~/Content/js/moment.min.js",
                "~/Scripts/angular-block-ui.js",
                "~/Components/Common/GlobalFunctions.js",
                "~/Content/enscroll/enscroll-0.6.1.min.js",
               // "~/Content/menukolagi/menuscript.js",
               // "~/Scripts/angular-route.js"
            };

            var coachJs = new string[]
            {
                "~/Content/assets/js/bootstrap/dropdown.js",
                "~/Content/assets/js/bootstrap/transition.js",
                "~/Content/assets/js/bootstrap/modal.js",
                "~/Content/assets/js/plugins/jscrollpane.min.js",
                "~/Content/assets/js/jquery.slimscroll.min.js",
                "~/Content/assets/js/r-js.js",
                "~/Content/assets/js/bootstrap/alert.js",
                "~/Content/js/moment.min.js",
                "~/Content/assets/js/bootstrap/collapse.js",
                "~/Content/footable/footable.all.min.js",
                "~/Content/assets/js/plugins/jquery.knob.js",
                "~/Scripts/angular-sanitize.min.js",
                "~/Scripts/ng-image-Crop-extended.js",
                "~/Content/fileupload/angular-file-upload.js",
                "~/Components/Common/angular-common.js",
                "~/Components/Common/scheduler-common.js",
                "~/Content/angular-inform/angular-animate.min.js",
                "~/Content/angular-inform/angular-inform.js",
                "~/Content/angular-inform/angular-showdown.js",
                "~/Content/angular-multiselect/angular-multi-select.js",
                "~/Content/angular-sortable/Sortable.js",
                "~/Content/angular-sortable/ng-sortable.js",
                "~/Content/ngTagsInput/ng-tags-input.min.js",
                "~/Content/angular-strap/modules/button.min.js",
                "~/Content/angular-strap/modules/dimensions.min.js",
                "~/Content/angular-strap/modules/tooltip.min.js",
                "~/Content/angular-moment/angular-moment.min.js",
                "~/Content/angular-knob/angular-knob.js",
                "~/AngularApp/src/BlackBarNotification/Coach/LayoutNotification.js",
                "~/AngularApp/src/BlackBarNotification/Coach/SubMenuOfUserBlackbar.js",
                "~/Content/angular-contextmenu/contextMenu.js"
            };

            var layoutPublicProfileJs = new string[]
            {
                //"~/Content/assets/js/bootstrap/dropdown.js",
                "~/Content/assets/js/bootstrap/transition.js",
                "~/Content/assets/js/bootstrap/modal.js",
               // "~/Content/assets/js/plugins/jscrollpane.min.js",
               // "~/Content/assets/js/jquery.slimscroll.min.js",
                "~/Content/assets/js/r-js.js",
                "~/Content/assets/js/bootstrap/alert.js",
                "~/Content/js/moment.min.js",
                "~/Content/assets/js/bootstrap/collapse.js",
                //"~/Content/footable/footable.all.min.js",
                "~/Content/assets/js/plugins/jquery.knob.js",
                "~/Scripts/angular-sanitize.min.js",
               // "~/Scripts/ng-image-Crop-extended.js",
                "~/Content/fileupload/angular-file-upload.js",
                "~/Components/Common/angular-common.js",
               // "~/Components/Common/scheduler-common.js",
                "~/Content/angular-inform/angular-animate.min.js",
                "~/Content/angular-inform/angular-inform.js",
                "~/Content/angular-inform/angular-showdown.js",
               // "~/Content/angular-multiselect/angular-multi-select.js",
                //"~/Content/angular-sortable/Sortable.js",
               // "//~/Content/angular-sortable/ng-sortable.js",
               // "~/Content/ngTagsInput/ng-tags-input.min.js",
               // "~/Content/angular-strap/modules/button.min.js",
                "~/Content/angular-strap/modules/dimensions.min.js",
                "~/Content/angular-strap/modules/tooltip.min.js",
                "~/Content/angular-moment/angular-moment.min.js",
                "~/Content/angular-knob/angular-knob.js",
            };

            var adminCoachIndexJs = new string[]
            {

                "~/AngularApp/src/AdminCoach/app.js",
                "~/AngularApp/src/AdminCoach/config.route.js",
                "~/Content/assets/fancybox/jquery.fancybox.js",
                "~/Content/assets/fancybox/helpers/jquery.fancybox-thumbs.js",
                "~/Content/assets/fancybox/helpers/jquery.fancybox-buttons.js",
                "~/Content/jquery-imagemapster/jquery.imagemapster.min.js",
                "~/AngularApp/src/Web/src/loading-bar.js",
                "~/AngularApp/src/AdminCoach/controller/JoinEventDetailCtrl.js",
                "~/AngularApp/src/AdminCoach/service/OrgRoleService.js",
                "~/AngularApp/src/AdminCoach/service/orgLicenseServices.js",
               
                //performance center ctrl
                "~/AngularApp/src/AdminCoach/controller/PerformanceCenter/PerformanceCenterCtrl.js",
                "~/AngularApp/src/AdminCoach/controller/PerformanceCenter/TickerCtrl.js",
                //coach profile js files
                "~/AngularApp/src/AdminCoach/controller/CoachProfile/InformationProfileCtrl.js",
                "~/AngularApp/src/AdminCoach/controller/CoachProfile/AddressCtrl.js",
                "~/AngularApp/src/AdminCoach/controller/CoachProfile/DocumentsCtrl.js",
                "~/AngularApp/src/AdminCoach/controller/CoachProfile/FamilyInformationCtrl.js",
                "~/AngularApp/src/AdminCoach/controller/CoachProfile/SportInformationCtrl.js",
                "~/AngularApp/src/AdminCoach/controller/CoachProfile/PreTeamInfoCtrl.js",
                "~/AngularApp/src/AdminCoach/controller/CoachProfile/AcaDemicInformationCtrl.js",
                //coach message js files
                "~/AngularApp/src/AdminCoach/controller/CoachMessage/MessageCtrl.js",
                "~/AngularApp/src/AdminCoach/controller/CoachMessage/MessageSliderForCoachCtrl.js",
                //coach notification js files
               "~/AngularApp/src/AdminCoach/controller/CoachNotification/ShowAllNotificationCtrl.js",
                //coach invitees js files
                "~/AngularApp/src/AdminCoach/controller/CoachInvite/InviteCtrl.js",
               //coach unsubscribe js files
               "~/AngularApp/src/AdminCoach/controller/CoachUnsubscribe/CoachUnsubscribeCtrl.js",
                //Team Roster controller JS Files
                "~/AngularApp/src/AdminCoach/controller/TeamRoster/TeamRosterApprovalCtrl.js",
                "~/AngularApp/src/AdminCoach/controller/TeamRoster/TeamRosterBaseballCtrl.js",
                "~/AngularApp/src/AdminCoach/controller/TeamRoster/TeamRosterSoccerCtrl.js",
                "~/AngularApp/src/AdminCoach/controller/TeamRoster/TeamRosterSoftballCtrl.js",
                "~/AngularApp/src/AdminCoach/controller/TeamRoster/TeamRosterHockeyCtrl.js",
                "~/AngularApp/src/AdminCoach/controller/TeamRoster/TeamRosterGeneralCtrl.js",
                "~/AngularApp/src/AdminCoach/controller/TeamRoster/TeamRosterUniformCtrl.js",

               // //Organization
                "~/AngularApp/src/CommonUser/controller/BasicPrimitives.js",
                "~/AngularApp/src/AdminCoach/controller/Organization/OrgInfoCtrl.js",
                "~/AngularApp/src/AdminCoach/controller/Organization/OrgContractTypeCtrl.js",
                "~/AngularApp/src/AdminCoach/controller/Organization/OrgMgmtCtrl.js",
                "~/AngularApp/src/AdminCoach/controller/Organization/OrgCoachInfoCtrl.js",
                "~/AngularApp/src/AdminCoach/controller/Organization/OrgSeasonCtrl.js",
                "~/AngularApp/src/AdminCoach/controller/Organization/OrgBankAccountCtrl.js",

                "~/AngularApp/src/AdminCoach/controller/Organization/OrganizationCtrl.js",
                "~/AngularApp/src/AdminCoach/controller/Organization/OrgRosterAndGamesCtrl.js",
                "~/AngularApp/src/AdminCoach/controller/Organization/OrgPlayerEligibilityCtrl.js",
                "~/AngularApp/src/AdminCoach/controller/Organization/OrgKpmAndStatisticsCtrl.js",
                "~/AngularApp/src/AdminCoach/controller/Organization/OrgNotificationCtrl.js",
                "~/AngularApp/src/AdminCoach/controller/Organization/OrgTickerCtrl.js",
                "~/AngularApp/src/AdminCoach/controller/Organization/OrgSponsorCtrl.js",
                "~/AngularApp/src/AdminCoach/controller/Organization/SetOrganizationSportsCtrl.js",
                "~/AngularApp/src/AdminCoach/controller/Organization/OrgPlayersCtrl.js",
                "~/AngularApp/src/AdminCoach/controller/organization/PlayerTrackerCtrl.js",
                "~/AngularApp/src/AdminCoach/controller/Organization/OrgManagementPrintCtrl.js",
                "~/AngularApp/src/AdminCoach/controller/Organization/OrgSeasonTeamCtrl.js",
                "~/AngularApp/src/AdminCoach/controller/Organization/RecruitingCoachCtrl.js",
                "~/AngularApp/src/AdminCoach/controller/Organization/OrganizationSubOrgCtrl.js",
                "~/AngularApp/src/AdminCoach/controller/Organization/OrgSmtpMailCtrl.js",
                "~/AngularApp/src/AdminCoach/controller/Organization/AddOrgPlayerFromAllPlayerCtrl.js",
                "~/AngularApp/src/AdminCoach/controller/Organization/OrganizationAppCtrl.js",
                "~/AngularApp/src/AdminCoach/controller/Organization/CoachMyAppCtrl.js",
                "~/AngularApp/src/AdminCoach/controller/Organization/OrgQueuedEmailCtrl.js",
                //game management
                "~/AngularApp/src/AdminCoach/controller/GameSchedulesCtrl.js",
               "~/AngularApp/src/AdminCoach/controller/GameRosterCtrl.js",
                "~/AngularApp/src/AdminCoach/controller/GameRosterSoccerCtrl.js",
                "~/AngularApp/src/AdminCoach/controller/GameRosterHockeyCtrl.js",
                "~/AngularApp/src/AdminCoach/controller/GameRosterApprovalCtrl.js",
                
                //League Management
                "~/AngularApp/src/AdminCoach/controller/League/OrgLeagueStandingsCtrl.js",
                "~/AngularApp/src/AdminCoach/controller/League/OrgLeaguePlayoffsCtrl.js",

               //Coach My Team controllers
                "~/AngularApp/src/AdminCoach/controller/MyTeamCtrl.js",
                //Coach Calendar Controller
               "~/AngularApp/src/AdminCoach/controller/CalendarCtrl.js",
                "~/AngularApp/src/CommonUser/controller/EventUnSubscribe.js",

                "~/AngularApp/src/CommonUser/controller/ProgramBuilder/ProgramBuilderCtrl.js",
                "~/AngularApp/src/CommonUser/controller/ProgramBuilder/ActivityPreviewCtrl.js",
                "~/AngularApp/src/CommonUser/controller/ProgramBuilder/ProgramPreviewCtrl.js",

               "~/AngularApp/src/CommonUser/controller/ProgramExecuteCtrl.js",
               //PE new
               "~/AngularApp/src/AdminCoach/controller/Program/ProgramExecuteCoachCtrl.js",
               "~/AngularApp/src/AdminCoach/controller/Program/AddPlayerInProgramExecuteCtrl.js",

               "~/AngularApp/src/CommonUser/controller/ProgramEvaluationModule.js",
                                
               //Tryout
                "~/AngularApp/src/AdminCoach/controller/TryoutAndEvaluation/TryoutCtrl.js",
                "~/AngularApp/src/AdminCoach/controller/TryoutAndEvaluation/ProgramRegistrantCtrl.js",
                "~/AngularApp/src/AdminCoach/controller/TryoutAndEvaluation/PlayerEvaluationCtrl.js",
                "~/AngularApp/src/AdminCoach/controller/TryoutAndEvaluation/AttendanceContractOfferCtrl.js",
                "~/AngularApp/src/AdminCoach/filter/Range.js",
                "~/AngularApp/src/CommonUser/controller/CommonCoachScheduler.js",
                "~/AngularApp/src/CommonUser/controller/CommonMyAgenda.js",
                "~/AngularApp/src/AdminCoach/controller/BaseBallGameStatsCtrl.js",
                "~/AngularApp/src/AdminCoach/controller/GameStatsSoccerCtrl.js",
                "~/AngularApp/src/CommonUser/controller/CoachPublicProfileCtrl.js",


                "~/AngularApp/src/CommonUser/controller/PlayerPublicProfile/PlayerPublicProfileCtrl.js",
                 "~/AngularApp/src/CommonUser/controller/PlayerPublicProfile/PPPAddressCtrl.js",
                "~/AngularApp/src/CommonUser/controller/PlayerPublicProfile/PPPFamilyInformationCtrl.js",
                "~/AngularApp/src/CommonUser/controller/PlayerPublicProfile/PPPAcademicInformationCtrl.js",
                "~/AngularApp/src/CommonUser/controller/PlayerPublicProfile/PPPSportInformationCtrl.js",
                "~/AngularApp/src/CommonUser/controller/PlayerPublicProfile/PPPUniformInformationCtrl.js",

                "~/AngularApp/src/CommonUser/controller/PlayerPublicProfile/CoachChangePlayerAvailableStatusCtrl.js",
                "~/AngularApp/src/CommonUser/controller/PlayerPublicProfile/PlayerCreditCardCaptureByCoachCtrl.js",

                "~/AngularApp/src/CommonUser/controller/HitterHandicap/HitterHandicapCtrl.js",
                "~/AngularApp/src/CommonUser/controller/HitterHandicap/HHReportCtrl.js",

                "~/AngularApp/src/CommonUser/controller/ContractModule.js",
                "~/AngularApp/src/CommonUser/controller/RedirectPageCtrl.js",

                "~/AngularApp/src/CommonUser/controller/Survey/SurveyFormViewerCtrl.js",
                "~/AngularApp/src/CommonUser/controller/Survey/SurveyReportCtrl.js",
                "~/AngularApp/src/CommonUser/controller/Survey/SurveyReportSliderCtrl.js",
                "~/AngularApp/src/CommonUser/controller/Survey/SurveyReportSliderViewByParentCtrl.js",

                "~/AngularApp/src/CommonUser/controller/LocationEntryCtrl.js",
                "~/AngularApp/src/AdminCoach/controller/LocationCtrl.js",
                //report  Controllers
                "~/AngularApp/src/AdminCoach/controller/Reports/ReportTryOutAdminCtrl.js",
                "~/AngularApp/src/AdminCoach/controller/Reports/ReportRankingHeightAndWeightCtrl.js",
                "~/AngularApp/src/AdminCoach/controller/Reports/ReportRankingBiometricCtrl.js",
                "~/AngularApp/src/AdminCoach/controller/Reports/ReportRankingActivityCtrl.js",

                "~/AngularApp/src/AdminCoach/controller/Reports/ReportComparingActivityCtrl.js", //Activity Report Comparison
                
                "~/AngularApp/src/AdminCoach/controller/Reports/ReportActivityHistoryCtrl.js",
                "~/AngularApp/src/AdminCoach/controller/Reports/ReportProgressCtrl.js",
                "~/AngularApp/src/AdminCoach/controller/Reports/TryOutDetailsReportPerPlayerCtrl.js",
                "~/AngularApp/src/AdminCoach/controller/Reports/ReportSurveyCtrl.js",
                "~/AngularApp/src/AdminCoach/controller/Reports/ReportSurveyPrintCtrl.js",
                "~/AngularApp/src/AdminCoach/controller/Reports/PaymentEventReportCtrl.js",
                "~/AngularApp/src/AdminCoach/controller/Reports/PaymentAndBalanceCtrl.js",
                "~/AngularApp/src/CommonUser/services/AuthServices.js",
                "~/AngularApp/src/AdminCoach/controller/License/CoachLicenseManager.js",
                "~/AngularApp/src/AdminCoach/controller/License/OrgBillingCtrl.js",
                "~/AngularApp/src/AdminCoach/controller/License/OrgCurrentBillCtrl.js",
                "~/AngularApp/src/AdminCoach/controller/License/OrgCreditCardCtrl.js",
                "~/AngularApp/src/AdminCoach/controller/License/OrgActivePlayerListCtrl.js",
                "~/AngularApp/src/AdminCoach/controller/License/EventPaymentPlayerCtrl.js",
                "~/AngularApp/src/CommonUser/controller/SearchModule.js",
                "~/AngularApp/src/AdminCoach/controller/Organization/CoachOrgGroup/CoachOrgGroupsCtrl.js",
                "~/AngularApp/src/CommonUser/controller/GroupMemberListModel.js",
                "~/AngularApp/src/AdminCoach/controller/Organization/OrgPaymentSettingCtrl.js",
                "~/AngularApp/src/AdminCoach/controller/Library/LibraryCtrl.js",
                "~/Content/jspdf/jspdf.min.js",
                "~/Content/jspdf/jspdf.plugin.autotable.js",
                "~/AngularApp/src/CommonUser/controller/ngJsonExportExcel.js",
                "~/AngularApp/src/AdminCoach/controller/Organization/EmailToRecruitingContactsCtrl.js",
                "~/AngularApp/src/AdminCoach/controller/Discount/DiscountCtrl.js",
                "~/AngularApp/src/AdminCoach/controller/Discount/AddEditDiscountCtrl.js",
                "~/AngularApp/src/AdminCoach/controller/Discount/DiscountSliderCtrl.js",
                "~/AngularApp/src/AdminCoach/controller/Organization/OrgMembershipFee/OrgMembershipFee.js",
                "~/AngularApp/src/AdminCoach/controller/Organization/OrgSetupWizardCtrl.js",
                "~/AngularApp/src/CommonUser/controller/OrganizationProfileSliderCtrl.js",
                "~/AngularApp/src/CommonUser/controller/angular-youtube-embed.js",
                "~/AngularApp/src/CommonUser/controller/PlayYoutubeVideoModule.js",

                "~/AngularApp/src/AdminCoach/controller/GameRosterSoftballCtrl.js",
                "~/AngularApp/src/CommonUser/controller/ProfileVideoPlayCtrl.js",
                "~/AngularApp/src/CommonUser/controller/PlayerImagePreviewCtrl.js",

                "~/AngularApp/src/CommonUser/controller/PlayerImageUploadCtrl.js",
               "~/AngularApp/src/CommonUser/controller/PlayerDocumentUploadCtrl.js",
                 "~/AngularApp/src/CommonUser/controller/PlayerProfileVideoUploadCtrl.js",

               // here
                "~/AngularApp/src/AdminCoach/controller/OrgStation/OrgStation.js",
                "~/AngularApp/src/AdminCoach/service/reservationService.js",
                "~/AngularApp/src/AdminCoach/controller/OrgStation/ReservationCtrl.js",
               "~/AngularApp/src/AdminCoach/controller/PerformanceCenter/CoachChangeAvailableStatusCtrl.js",
               "~/AngularApp/src/AdminCoach/controller/Reports/ReportInjuryCtrl.js",
                "~/AngularApp/src/AdminCoach/controller/Reports/ReservationReportCtrl.js",
               "~/AngularApp/src/AdminCoach/controller/OrgStation/MyReservationCtrl.js",
               "~/AngularApp/src/AdminCoach/controller/Reports/MemberShipPaymentReportCtrl.js",
               "~/AngularApp/src/AdminCoach/controller/Reports/GenerateBill/GBPlayerListTemplateCtrl.js",

                //player monthly activity log controller
               "~/AngularApp/src/AdminCoach/controller/Organization/playerMonthlyActivityLogCtrl.js",
               "~/AngularApp/src/CommonUser/controller/playerActivityLogPrintCtrl.js",
               "~/AngularApp/src/AdminCoach/controller/OrgStation/ReservationApprovalCtrl.js",
               "~/AngularApp/src/AdminCoach/controller/License/LicenseWizardSetupCtrl.js",
               "~/AngularApp/src/CommonUser/controller/ngclipboard.js",
               "~/AngularApp/src/AdminCoach/controller/License/LicenseDetailsCtrl.js",
               "~/AngularApp/src/AdminCoach/controller/License/LicenseUpgradeDowngradeCtrl.js",
               "~/AngularApp/src/AdminCoach/controller/Reports/EventReportByUserCtrl.js",
               "~/AngularApp/src/AdminCoach/controller/Organization/OrgShareDocument/OrgShareFilesCtrl.js",
               "~/AngularApp/src/AdminCoach/controller/License/MessageForEnterpriseLicenseCtrl.js",
               "~/AngularApp/src/AdminCoach/controller/OrgOccasion/OrgOccasionCtrl.js",
               "~/AngularApp/src/AdminCoach/controller/Reports/GameInjuryReport.js",
               "~/AngularApp/src/AdminCoach/controller/License/LicenseAssignToPlayerCtrl.js",
               "~/AngularApp/src/AdminCoach/controller/NotificationSetting/NotificationSettingCtrl.js",
               "~/AngularApp/src/AdminCoach/controller/OrgPermission/OrgPermissionCtrl.js",
               "~/AngularApp/src/CommonUser/controller/EventAttendeesPrint.js",
               "~/AngularApp/src/AdminCoach/controller/Organization/OrgAccessTokenCtrl.js",
               "~/AngularApp/src/AdminCoach/controller/OrgKpm/OrgKpmCtrl.js",
               "~/AngularApp/src/AdminCoach/controller/SalesagentCommission/SalesAgentComissionCtrl.js",
              "~/AngularApp/src/CommonUser/controller/Chat/ChatCtrl.js",
              "~/AngularApp/src/CommonUser/controller/PartnerCtrl.js"

             // "~/AngularApp/src/CommonUser/controller/PlayerActivityLog/ActivityLogEntryCtrl.js"

            };

            var coachLayoutCss = new string[]
            {
                "~/Content/assets/css/bootstrap.min.css",
                "~/Content/angular-inform/angular-inform.min.css",
                "~/Content/angular-multiselect/angular-multi-select.css",
                "~/Content/footable/footable.core.min.css",
                "~/Content/enscroll/enscroll.css",
                "~/Content/assets/kendo_new_new/kendo.common-material.min.css",
                "~/Content/assets/kendo_new_new/kendo.material.min.css",
                "~/Content/assets/kendo_new_new/kendo.material.mobile.min.css",
                "~/Content/ngTagsInput/ng-tags-input.min.css",
                "~/Content/ngTagsInput/ng-tags-input.bootstrap.min.css",
                "~/Content/block-ui/Content/angular-block-ui.css",
                "~/Content/assets/css/style.css",
                "~/Content/assets/css/r-dash.css",
                "~/Content/menukolagi/menustyles.css",
                "~/Content/quick-fixes.css",
                "~/Content/css/loading-bar.css",
                "~/WebContent/assets/css/font-awesome.min.css",
                "~/Content/smart-menu-bootstrap/jquery.smartmenus.bootstrap.css"

            };

            var publicProfileLayoutCss = new string[]
            {
                "~/Content/assets/css/bootstrap.min.css",
               // "~/Content/angular-inform/angular-inform.min.css",
                //"~/Content/angular-multiselect/angular-multi-select.css",
               // "~/Content/footable/footable.core.min.css",
                "~/Content/enscroll/enscroll.css",
                //"~/Content/assets/kendo_new_new/kendo.common-material.min.css",
                //"~/Content/assets/kendo_new_new/kendo.material.min.css",
                //"~/Content/assets/kendo_new_new/kendo.material.mobile.min.css",
               //  "~/Content/ngTagsInput/ng-tags-input.min.css",
                "~/Content/ngTagsInput/ng-tags-input.bootstrap.min.css",
                "~/Content/block-ui/Content/angular-block-ui.css",
                "~/Content/assets/css/style.css",
                "~/Content/assets/css/r-dash.css",
               // "~/Content/menukolagi/menustyles.css",
                "~/Content/quick-fixes.css",
                //"~/Content/css/loading-bar.css"
            };

            /*Mobile Web view*/
            var mobileWebViewJs = new string[]
            {
                "~/WebContent/js/jquery.js",
                "~/Scripts/angular.min.js",
                "~/Scripts/angular-route.js",
                "~/WebContent/js/bootstrap.min.js",
                "~/MobileViewAngularApp/MvConfirmAndAlert/js/custom-alert.min.js",
                "~/Content/js/moment.min.js",
                "~/Content/angular-inform/angular-inform.js",
                "~/MobileViewAngularApp/MvComponent/MobViewGlobalFunctions.js",
                "~/Scripts/angular-credit-cards.js",
                "~/landing/js/vendor/jquery.carouFredSel-6.2.1-packed.js",
                "~/landing/js/vendor/jquery.touchSwipe.min.js",
                "~/MobileViewAngularApp/src/MobileView/app.js",
                "~/MobileViewAngularApp/src/MobileView/config.route.js",
                "~/MobileViewAngularApp/MvComponent/mobview-angular-common.js",
                "~/MobileViewAngularApp/src/MobileView/controller/MvEventDetailCtrl.js",
                "~/MobileViewAngularApp/src/MobileView/controller/MvPaymentCtrl.js",
                "~/MobileViewAngularApp/src/MobileView/controller/MvPaymentSuccessCtrl.js",
                "~/MobileViewAngularApp/src/MobileView/controller/MvBillingAddressCtrl.js",
                "~/MobileViewAngularApp/src/MobileView/controller/MvProgramExecuteCtrl.js",
                "~/MobileViewAngularApp/src/MobileView/controller/MvProgramExecuteCoachCtrl.js",
                "~/MobileViewAngularApp/src/MobileView/controller/MvProgramExecuteCoachV2Ctrl.js",
                "~/MobileViewAngularApp/src/MobileView/controller/MvInjuryReportCtrl.js",
                "~/MobileViewAngularApp/src/MobileView/controller/MvEvaluationReportCtrl.js",
                "~/MobileViewAngularApp/src/MobileView/controller/MvSurveyReportCtrl.js",
                "~/MobileViewAngularApp/src/MobileView/controller/MvActivityEntryCtrl.js",
                "~/MobileViewAngularApp/src/MobileView/bootstrap-datepicker.js",
                "~/MobileViewAngularApp/src/MobileView/controller/PlayerActivityLog/MvPlayerActivityLogCtrl.js",
                "~/MobileViewAngularApp/src/MobileView/controller/MvPlayerEvaluationReport/MvPlayerEvaluationReportCtrl.js",
                "~/MobileViewAngularApp/src/MobileView/controller/MvTakeSurvey/MvTakeSurveyPageCtrl.js",
                "~/MobileViewAngularApp/src/MobileView/controller/MvTakeSurvey/MvBodyPartImageViewCtrl.js"
            };

            var mobileWebViewCss = new string[]
            {
                "~/Content/angular-inform/angular-inform.min.css",
                "~/Content/assets/css/bootstrap.min.css",
                "~/Content/angular-inform/angular-inform.min.css",
                "~/WebContent/assets/css/font-awesome.min.css",
                "~/MobileViewAngularApp/css/m-style.css",
                "~/MobileViewAngularApp/MvConfirmAndAlert/css/custom-alert.css",
                "~/MobileViewAngularApp/css/datepicker.css",
                "~/MobileViewAngularApp/css/chosen.min.css"
            };



            /*Mobile Web view*/
            var mobileWebViewJsV2 = new string[]
            {
                "~/WebContent/js/jquery.js",
                "~/Scripts/angular.min.js",
                "~/Scripts/angular-route.js",
                "~/WebContent/js/bootstrap.min.js",
               // "~/MobileViewAngularAppV2/MvConfirmAndAlert/js/custom-alert.min.js",
                "~/Content/js/moment.min.js",
                "~/Content/angular-inform/angular-inform.js",
                "~/MobileViewAngularAppV2/MvComponent/MobViewGlobalFunctions.js",
                "~/Scripts/angular-credit-cards.js",
                "~/landing/js/vendor/jquery.carouFredSel-6.2.1-packed.js",
                "~/landing/js/vendor/jquery.touchSwipe.min.js",
                "~/MobileViewAngularAppV2/src/MobileView/app.js",
                "~/MobileViewAngularAppV2/src/MobileView/config.route.js",
                "~/MobileViewAngularAppV2/MvComponent/mobview-angular-common.js",
                "~/MobileViewAngularAppV2/src/MobileView/controller/MvEventDetailCtrl.js",
                "~/MobileViewAngularAppV2/src/MobileView/controller/MvPaymentCtrl.js",
                "~/MobileViewAngularAppV2/src/MobileView/controller/MvPaymentSuccessCtrl.js",
                "~/MobileViewAngularAppV2/src/MobileView/controller/MvBillingAddressCtrl.js",
                "~/MobileViewAngularAppV2/src/MobileView/controller/MvProgramExecuteCtrl.js",
                "~/MobileViewAngularAppV2/src/MobileView/controller/MvProgramExecuteCoachCtrl.js",
                "~/MobileViewAngularAppV2/src/MobileView/controller/MvProgramExecuteCoachV2Ctrl.js",
                "~/MobileViewAngularAppV2/src/MobileView/controller/MvInjuryReportCtrl.js",
                "~/MobileViewAngularAppV2/src/MobileView/controller/MvEvaluationReportCtrl.js",
                "~/MobileViewAngularAppV2/src/MobileView/controller/MvSurveyReportCtrl.js",
                "~/MobileViewAngularAppV2/src/MobileView/controller/MvActivityEntryCtrl.js",
                "~/MobileViewAngularAppV2/src/MobileView/bootstrap-datepicker.js",
                "~/MobileViewAngularAppV2/src/MobileView/controller/PlayerActivityLog/MvPlayerActivityLogCtrl.js",
                "~/MobileViewAngularAppV2/src/MobileView/controller/MvPlayerEvaluationReport/MvPlayerEvaluationReportCtrl.js",
                "~/MobileViewAngularAppV2/src/MobileView/controller/MvTakeSurvey/MvTakeSurveyPageCtrl.js",
                "~/MobileViewAngularAppV2/src/MobileView/controller/MvTakeSurvey/MvBodyPartImageViewCtrl.js"
            };

            var mobileWebViewCssV2 = new string[]
            {
                "~/Content/angular-inform/angular-inform.min.css",
                "~/Content/assets/css/bootstrap.min.css",
                "~/Content/angular-inform/angular-inform.min.css",
                "~/WebContent/assets/css/font-awesome.min.css",
                "~/MobileViewAngularAppV2/css/m-style.css",
                "~/MobileViewAngularAppV2/MvConfirmAndAlert/css/custom-alert.css",
                "~/MobileViewAngularAppV2/css/datepicker.css",
                "~/MobileViewAngularAppV2/css/chosen.min.css"
            };


            //********* _LayoutWebSPA **********//
            bundles.Add(new StyleBundle("~/bundles/webLayoutCss").Include(webLayoutCss));
            bundles.Add(new ScriptBundle("~/bundles/WebLayoutJs").Include(WebLayoutJs));
            bundles.Add(new ScriptBundle("~/bundles/WebLayoutAppJs").Include(WebLayoutAppJs));

            //********* _LayoutAccountSPA *******//
            bundles.Add(new ProperStyleBundle("~/bundles/accountLayoutCss").Include(accountLayoutCss));
            bundles.Add(new ScriptBundle("~/bundles/accountLayoutJs").Include(accountLayoutJs));
            bundles.Add(new ScriptBundle("~/bundles/accountAppJs").Include(accountAppJs));

            //********* _LayoutParentSPA *******//
            bundles.Add(new ScriptBundle("~/bundles/commonParentJs").Include(commonParentJs));

            //********* _LayoutPlayerSPA *******//
            bundles.Add(new ScriptBundle("~/bundles/commonPlayerJs").Include(commonPlayerJs));
            bundles.Add(new ScriptBundle("~/bundles/playerJs").Include(playerJs));
            bundles.Add(new ScriptBundle("~/bundles/playerIndexJs").Include(playerIndexJs));
            bundles.Add(new ProperStyleBundle("~/bundles/playerLayoutCss").Include(playerLayoutCss));

            //********* _LayoutCoachSPA *******//
            bundles.Add(new ScriptBundle("~/bundles/commonJs").Include(commonJs));
            bundles.Add(new ScriptBundle("~/bundles/coachJs").Include(coachJs));
            bundles.Add(new ScriptBundle("~/bundles/adminCoachIndexJs").Include(adminCoachIndexJs));
            bundles.Add(new ProperStyleBundle("~/bundles/coachLayoutCss").Include(coachLayoutCss));

            //********* _LayoutPublicProfile *******//
            bundles.Add(new ScriptBundle("~/bundles/publicProfileCommonJs").Include(publicProfileCommonJs));
            bundles.Add(new ProperStyleBundle("~/bundles/publicProfileLayoutCss").Include(publicProfileLayoutCss));
            bundles.Add(new ScriptBundle("~/bundles/layoutPublicProfileJs").Include(layoutPublicProfileJs));

            //********* MobileView **********//
            bundles.Add(new StyleBundle("~/bundles/mobileWebViewCss").Include(mobileWebViewCss));
            bundles.Add(new ScriptBundle("~/bundles/mobileWebViewJs").Include(mobileWebViewJs));


            //********* MobileView v2 **********//
            bundles.Add(new StyleBundle("~/bundles/mobileWebViewCssV2").Include(mobileWebViewCssV2));
            bundles.Add(new ScriptBundle("~/bundles/mobileWebViewJsV2").Include(mobileWebViewJsV2));

            // IMPORTANT !! Please don't change this value. Use the key "UseBundle" in web.config file under AppSettings section instead
            BundleTable.EnableOptimizations = (WebConfigurationManager.AppSettings["UseBundle"] == "true");

        }
    }
}
