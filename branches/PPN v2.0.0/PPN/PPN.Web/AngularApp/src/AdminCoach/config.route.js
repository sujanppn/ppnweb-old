/// <reference path="views/License/orgPlayerLicenseMap.html" />


(function (app) {
    // 'use strict';

    app.config(['$routeProvider', 'PPN_APP_VERSION', function ($routeProvider, PPN_APP_VERSION) {

        var v = '?v=' + PPN_APP_VERSION["FileVersion"];

        $routeProvider.
            when('/organization', {
                templateUrl: baseURL + '/AngularApp/src/AdminCoach/views/organization/organization.html' + v
            }).
            when('/coachmyapp', {
                templateUrl: baseURL + '/AngularApp/src/AdminCoach/views/organization/coachmyapp.html' + v,
                controller: 'CoachMyAppCtrl'
            }).
            when('/home/', {
                templateUrl: baseURL + '/AngularApp/src/AdminCoach/views/PerformanceCenter/home_v2.html' + v
            }).
            when('/profile', {
                templateUrl: baseURL + '/AngularApp/src/AdminCoach/views/CoachProfile/profile.html' + v,
                controller: 'InformationProfileCtrl'
            }).
            when('/messages', {
                templateUrl: baseURL + '/AngularApp/src/AdminCoach/views/CoachMessage/messages.html' + v
            }).
            when('/allnotification', {
                templateUrl: baseURL + '/AngularApp/src/AdminCoach/views/CoachNotification/allNotification.html' + v,
                controller: 'ShowAllNotificationCtrl'
            }).
            when('/invite', {
                templateUrl: baseURL + '/AngularApp/src/AdminCoach/views/CoachInvite/invite.html' + v,
                controller: 'InviteCtrl',
                resolve: resolver(true)
            }).
            when('/coachunsubscribe', {
                templateUrl: baseURL + '/AngularApp/src/AdminCoach/views/CoachUnsubscribe/coachUnsubscribe.html' + v
            }).
            when('/teamManagement', {
                templateUrl: baseURL + '/AngularApp/src/AdminCoach/views/organization/teamManagement.html' + v,
                resolve: resolver(true)
            }).
            when('/playertracker', {
                templateUrl: baseURL + '/AngularApp/src/AdminCoach/views/organization/playerTracker.html' + v
            }).
            when('/rosterapproval', {
                templateUrl: baseURL + '/AngularApp/src/AdminCoach/views/TeamRoster/teamRosterApproval.html' + v
            }).
            when('/teamroster', {
                templateUrl: baseURL + '/AngularApp/src/AdminCoach/views/TeamRoster/teamRosterBaseball.html' + v
            }).
            when('/teamrosterprint', {
                templateUrl: baseURL + '/AngularApp/src/AdminCoach/views/TeamRoster/TeamRosterPrint.html' + v
            }).
            when('/gameRosterPrint', {
                templateUrl: baseURL + '/AngularApp/src/AdminCoach/views/gameRosterPrint.html' + v,
                controller: 'GameRosterCtrl'
            }).
            when('/gameRosterPrintLineup', {
                templateUrl: baseURL + '/AngularApp/src/AdminCoach/views/gameRosterPrintLineup.html' + v,
                controller: 'GameRosterCtrl'
            }).
            when('/teamRosterPrintLineup', {
                templateUrl: baseURL + '/AngularApp/src/AdminCoach/views/TeamRoster/teamRosterPrintLineup.html' + v,
                controller: 'TeamRosterBaseballCtrl'
            }).
            when('/gameRosterPrintForCoach', {
                templateUrl: baseURL + '/AngularApp/src/AdminCoach/views/gameRosterPrintForCoach.html' + v,
                controller: 'GameRosterCtrl'
            }).
            when('/teamRosterPrintForCoach', {
                templateUrl: baseURL + '/AngularApp/src/AdminCoach/views/TeamRoster/teamRosterPrintForCoach.html' + v,
                controller: 'TeamRosterBaseballCtrl'
            }).
            when('/gameRosterSoccerPrintForCoach', {
                templateUrl: baseURL + '/AngularApp/src/AdminCoach/views/gameRosterSoccerPrintForCoach.html' + v,
                controller: 'GameRosterSoccerCtrl'
            }).
            when('/gameRosterSoccerPrintLineup', {
                templateUrl: baseURL + '/AngularApp/src/AdminCoach/views/gameRosterSoccerPrintLineup.html' + v,
                controller: 'GameRosterSoccerCtrl'
            }).
            when('/orgrulesandsettings', {
                templateUrl: baseURL + '/AngularApp/src/AdminCoach/views/organization/orgRulesAndSettings.html' + v
            }).
            when('/orgleaguestandings', {
                templateUrl: baseURL + '/AngularApp/src/AdminCoach/views/League/OrgLeagueStandings.html' + v,
            }).
            when('/orgleagueplayoffs', {
                templateUrl: baseURL + '/AngularApp/src/AdminCoach/views/League/OrgLeaguePlayoffs.html' + v,
            }).
            when('/gamemanagement/', {
                templateUrl: baseURL + '/AngularApp/src/AdminCoach/views/gameSchedules.html' + v,
                controller: 'GameSchedulesCtrl',
                reloadOnSearch: false,
                resolve: {
                    //lookup_EventTypes: ['$q', 'lookupService', function ($q, lookupService) {
                    //    // Wait until both resources have resolved their promises, then return this promise
                    //    resolver(true);
                    //    return $q.all(lookupService.getEventTypes());
                    //}]
                    lookup_EventTypes: ['lookupService', function (lookupService) {
                        return lookupService.getEventTypes();
                    }]
                }
            }).
            when('/gameroster', {
                templateUrl: baseURL + '/AngularApp/src/AdminCoach/views/gameRoster.html' + v
            }).
            when('/gamerostersoccer', {
                templateUrl: baseURL + '/AngularApp/src/AdminCoach/views/gameRosterSoccer.html' + v
            }).
            when('/gamerosterhockey', {
                templateUrl: baseURL + '/AngularApp/src/AdminCoach/views/gameRosterHockey.html' + v
            }).
            when('/gamerostersoftball', {
                templateUrl: baseURL + '/AngularApp/src/AdminCoach/views/gameRosterSoftball.html' + v
            }).
            when('/gameRosterHockeyPrintForCoach', {
                templateUrl: baseURL + '/AngularApp/src/AdminCoach/views/gameRosterHockeyPrintForCoach.html' + v,
                controller: 'GameRosterHockeyCtrl',
            }).
            when('/teamrostersoccer', {
                templateUrl: baseURL + '/AngularApp/src/AdminCoach/views/TeamRoster/teamRosterSoccer.html' + v
            }).
            when('/teamrostersoccerprint', {
                templateUrl: baseURL + '/AngularApp/src/AdminCoach/views/TeamRoster/teamRosterSoccerPrint.html' + v
            }).
            when('/teamrosterhockeyprint', {
                templateUrl: baseURL + '/AngularApp/src/AdminCoach/views/TeamRoster/teamrosterhockeyprint.html' + v
            }).
            when('/teamrosteruniformprint', {
                templateUrl: baseURL + '/AngularApp/src/AdminCoach/views/TeamRoster/teamRosterUniformPrint.html' + v
            }).
            when('/coachmyteams/', {
                templateUrl: baseURL + '/AngularApp/src/AdminCoach/views/coachMyTeams.html' + v,
                controller: 'MyTeamCtrl',
                resolve: {
                    lookup_SeasonTeam: ['lookupSeasonTeamService', 'localStorageService', function (lookupSeasonTeamService, localStorageService) {
                        return lookupSeasonTeamService.getSeasonList(localStorageService.getOrgId(), localStorageService.getSeasonId());
                    }]
                }
            }).
            when('/coachcalendar/', {
                templateUrl: baseURL + '/AngularApp/src/AdminCoach/views/coachCalendar.html' + v,
                resolve: resolver(true)
            }).
            when('/evaluation/', {
                templateUrl: baseURL + '/AngularApp/src/AdminCoach/views/TryoutAndEvaluation/evaluation.html' + v,
                resolve: resolver(true),
                reloadOnSearch: false
            }).
            when('/registrant', {
                templateUrl: baseURL + '/AngularApp/src/AdminCoach/views/TryoutAndEvaluation/registrant.html' + v,
                controller: 'ProgramRegistrantCtrl'
            }).
            when('/playerevaluation', {
                templateUrl: baseURL + '/AngularApp/src/AdminCoach/views/TryoutAndEvaluation/playerEvaluation.html' + v,
                controller: 'PlayerEvaluationCtrl',
                reloadOnSearch: false
            }).
            when('/dev1', {
                templateUrl: baseURL + '/AngularApp/src/AdminCoach/views/dev1.html' + v
            }).
            when('/eventUnSubscribe', {
                templateUrl: baseURL + '/AngularApp/src/CommonUser/views/eventUnSubscribe.html' + v
            }).
            when('/gamerosterapproval', {
                templateUrl: baseURL + '/AngularApp/src/AdminCoach/views/gameRosterApproval.html' + v
            }).
            when('/gameScore', {
                templateUrl: baseURL + '/AngularApp/src/AdminCoach/views/gameScore.html' + v
            }).
            when('/programbuilder/', {
                templateUrl: baseURL + '/AngularApp/src/CommonUser/views/programbuilder.html' + v,
                controller: 'ProgramBuilderCtrl',
                resolve: resolver(true)
            }).
            when('/programsagenda/', {
                templateUrl: baseURL + '/AngularApp/src/CommonUser/views/programListPage.html' + v,
                controller: 'TryoutCtrl'
            }).
            when('/allplayers', {
                templateUrl: baseURL + '/AngularApp/src/AdminCoach/views/organization/OrgPlayers.html' + v,
                controller: 'OrgPlayersCtrl',
                resolve: {
                    lookup_ActiveLicenseList: ['lookupService', 'localStorageService', function (lookupService, localStorageService) {
                        return lookupService.ActiveLicenseList(localStorageService.getOrgId());
                    }]
                }
            }).
            when('/orgseasons', {
                templateUrl: baseURL + '/AngularApp/src/AdminCoach/views/organization/orgSeasons.html' + v,
                controller: 'OrgSeasonCtrl'
            }).
            when('/contract', {
                templateUrl: baseURL + '/AngularApp/src/CommonUser/views/userOwnContract.html' + v,
                controller: 'UserOwnContractCtrl'
            }).
            when('/surveyreport', {
                templateUrl: baseURL + '/AngularApp/src/CommonUser/views/surveyreport.html' + v
            }).
            when('/teamrostergeneral', {
                templateUrl: baseURL + '/AngularApp/src/AdminCoach/views/TeamRoster/teamRosterGeneral.html' + v
            }).
            when('/teamrostergeneralprint', {
                templateUrl: baseURL + '/AngularApp/src/AdminCoach/views/TeamRoster/teamRosterGeneralPrint.html' + v
            }).
            when('/teamrosterhockey', {
                templateUrl: baseURL + '/AngularApp/src/AdminCoach/views/TeamRoster/teamRosterHockey.html' + v
            }).
            when('/teamrostersoftball', {
                templateUrl: baseURL + '/AngularApp/src/AdminCoach/views/TeamRoster/teamRosterSoftball.html' + v
            }).
            when('/redirect', {
                templateUrl: baseURL + '/AngularApp/src/CommonUser/views/redirectPage.html' + v,
                controller: 'RedirectPageCtrl'
            }).
            when('/location', {
                templateUrl: baseURL + '/AngularApp/src/AdminCoach/views/location.html' + v,
                reloadOnSearch: false
            }).
            when('/reportTryout', {
                templateUrl: baseURL + '/AngularApp/src/AdminCoach/views/reports/reportTryOutAdmin.html' + v,
                controller: 'ReportTryOutAdminCtrl'
			}).

			when('/reportHH', {
				templateUrl: baseURL + '/AngularApp/src/CommonUser/views/HitterHandicap/HHReport.html' + v,
				controller: 'HHReportCtrl'
			}).
            when('/tryreportperplayerprint', {
                templateUrl: baseURL + '/AngularApp/src/AdminCoach/views/reports/reportTryOutRptPerPlayerPrint.html' + v,
                controller: 'TryOutDetailsReportPerPlayerCtrl'
			}).

			when('/HHperplayerprint', {
				templateUrl: baseURL + '/AngularApp/src/CommonUser/views/HitterHandicap/HHPerPlayerPrint.html' + v,
				controller: 'HitterHandicapCtrl'
			}).

            when('/reportheightandweight', {
                templateUrl: baseURL + '/AngularApp/src/AdminCoach/views/reports/reportheightandweight.html' + v
            }).
            when('/reportheightweightprint', {
                templateUrl: baseURL + '/AngularApp/src/AdminCoach/views/reports/reportheightandweightprint.html' + v
            }).
            when('/reportbiometrics', {
                templateUrl: baseURL + '/AngularApp/src/AdminCoach/views/reports/reportbiometrics.html' + v
            }).
            when('/reportbiometricsprint', {
                templateUrl: baseURL + '/AngularApp/src/AdminCoach/views/reports/reportbiometricsprint.html' + v
            }).
            when('/reportactivity', {
                templateUrl: baseURL + '/AngularApp/src/AdminCoach/views/reports/reportactivity.html' + v
            }).
            when('/reportactivitycomparison', {
                templateUrl: baseURL + '/AngularApp/src/AdminCoach/views/reports/reportactivitycomparison.html' + v
            }).
            when('/reportactivityhistory', {
                templateUrl: baseURL + '/AngularApp/src/AdminCoach/views/reports/reportActivityHistory.html' + v
            }).
            when('/reportprogress', {
                templateUrl: baseURL + '/AngularApp/src/AdminCoach/views/reports/reportprogress.html' + v
            }).
            when('/reportsurvey', {
                templateUrl: baseURL + '/AngularApp/src/AdminCoach/views/reports/reportsurvey.html' + v
            }).
            when('/reportsurveyprint', {
                templateUrl: baseURL + '/AngularApp/src/AdminCoach/views/reports/reportsurveyPrint.html' + v
            }).
            when('/license', {
                templateUrl: baseURL + '/AngularApp/src/AdminCoach/views/License/orgLicense.html' + v,
                resolve: checkLicensePageAccess()
            }).
            when('/working', {
                templateUrl: baseURL + '/AngularApp/src/CommonUser/views/working.html' + v
            }).
            when('/event', {
                templateUrl: baseURL + '/AngularApp/src/AdminCoach/views/eventInformation.html' + v
            }).
            when('/nutrition/', {
                templateUrl: baseURL + '/AngularApp/src/CommonUser/views/nutrition.html' + v
            }).
            when('/activityreport/', {
                templateUrl: baseURL + '/AngularApp/src/AdminCoach/views/activityReport.html' + v
            }).
            when('/programs/', {
                templateUrl: baseURL + '/AngularApp/src/CommonUser/views/programListPage.html' + v,
                controller: 'ProgramListCtrl',
                resolve: resolver(true)
            }).
            when('/OrgManagementPrint', {
                templateUrl: baseURL + '/AngularApp/src/AdminCoach/views/organization/OrgManagementPrint.html' + v,
                reloadOnSearch: false,
            }).
            when('/organizationsuborg', {
                templateUrl: baseURL + '/AngularApp/src/AdminCoach/views/organization/OrganizationSubOrg.html' + v
            }).
            when('/coachmanagement', {
                templateUrl: baseURL + '/AngularApp/src/AdminCoach/views/organization/coachManagement.html' + v,
                resolve: checkCoachIsAdminOrNot()
            }).
            when('/billing', {
                templateUrl: baseURL + '/AngularApp/src/AdminCoach/views/License/orgBilling.html' + v,
                resolve: checkLicensePageAccess()
            }).
            when('/search', {
                templateUrl: baseURL + '/AngularApp/src/CommonUser/views/search.html' + v
            }).
            when('/orgqueuedemail', {
                templateUrl: baseURL + '/AngularApp/src/AdminCoach/views/organization/orgQueuedEmail.html' + v
            }).
            when('/error404', {
                templateUrl: baseURL + '/AngularApp/src/AdminCoach/views/ErrorPages/error404.html' + v
            }).
            when('/error401', {
                templateUrl: baseURL + '/AngularApp/src/AdminCoach/views/ErrorPages/error401.html' + v
            }).
            when('/groups', {
                templateUrl: baseURL + '/AngularApp/src/AdminCoach/views/organization/CoachOrgGroup/groups.html' + v
            }).
            when('/library', {
                templateUrl: baseURL + '/AngularApp/src/AdminCoach/views/library/library.html' + v
            }).
            when('/paymenteventreport', {
                templateUrl: baseURL + '/AngularApp/src/AdminCoach/views/Reports/paymenteventreports.html' + v
            }).
            when('/paymentandbalance', {
                templateUrl: baseURL + '/AngularApp/src/AdminCoach/views/Reports/paymentandbalace.html' + v
            }).
            when('/emailtorecruiters', {
                templateUrl: baseURL + '/AngularApp/src/AdminCoach/views/organization/emailToRecruitingContacts.html' + v
            }).
            when('/discount', {
                templateUrl: baseURL + '/AngularApp/src/AdminCoach/views/Discount/discount.html' + v
            }).
            when('/orgmembership', {
                templateUrl: baseURL + '/AngularApp/src/AdminCoach/views/organization/OrgMembershipFee/orgMembershipFeeSetting.html' + v
            }).
            when('/orgsetupwizard', {
                templateUrl: baseURL + '/AngularApp/src/AdminCoach/views/organization/orgSetupWizard.html' + v
            }).
            when('/chat', {
                templateUrl: baseURL + '/AngularApp/src/CommonUser/views/Chat/chatApp.html' + v
            }).
            //when('/programExecuteV3first', {
            //    templateUrl: baseURL + '/AngularApp/src/CommonUser/views/ProgramExecuteV3first.html' + v,
            //}).
            //when('/programExecuteV3', {
            //    templateUrl: baseURL + '/AngularApp/src/CommonUser/views/ProgramExecuteV3.html' + v,
            //}).
            when('/orgstation', {
                templateUrl: baseURL + '/AngularApp/src/AdminCoach/views/OrgStation/orgStation_List.html' + v,
                controller: 'OrgStationCtrl'
            }).
            when('/injuryReport', {
                templateUrl: baseURL + '/AngularApp/src/AdminCoach/views/Reports/injuryReport.html' + v
            }).
            when('/injuryReportprint', {
                templateUrl: baseURL + '/AngularApp/src/AdminCoach/views/reports/injuryReportPrint.html' + v
            }).
            when('/reservation', {
                templateUrl: baseURL + '/AngularApp/src/AdminCoach/views/OrgStation/reservationScheduler.html' + v,
                controller: 'ReservationSchedulerCtrl',
                resolve: {
                    lookup_LocationList: ['lookupService', 'localStorageService', function (lookupService, localStorageService) {
                        return lookupService.getLocationList(localStorageService.getOrgId());
                    }]
                }
            }).
            when('/reservationReport', {
                templateUrl: baseURL + '/AngularApp/src/AdminCoach/views/reports/reservationReport.html' + v,
                controller: 'ReservationReportCtrl'
            }).
            when('/membershipPaymentReport', {
                templateUrl: baseURL + '/AngularApp/src/AdminCoach/views/reports/membershipPaymentReport.html' + v
            }).
            when('/cardNumberUpdate', {
                templateUrl: baseURL + '/AngularApp/src/AdminCoach/views/cardNumberUpdate.html' + v
            }).
            when('/playerActivityLog', {
                templateUrl: baseURL + '/AngularApp/src/AdminCoach/views/organization/playerMonthlyActivityLog.html' + v
            }).
            //when('/playerActivityLogPrint', {
            //    templateUrl: baseURL + '/AngularApp/src/AdminCoach/views/organization/playerMonthlyActivityLogPrint.html',
            //}).
            when('/playerActivityLogPrint', {
                templateUrl: baseURL + '/AngularApp/src/CommonUser/views/playerActivityLogPrint.html' + v
            }).
            when('/reservationApproval', {
                templateUrl: baseURL + '/AngularApp/src/AdminCoach/views/OrgStation/reservationApprovalList.html' + v,
                controller: 'ReservationApprovalCtrl'
            }).
            when('/reservationReportPrint', {
                templateUrl: baseURL + '/AngularApp/src/AdminCoach/views/Reports/reservationReportPrint.html' + v
            }).
            when('/licenseWizardSetup', {
                templateUrl: baseURL + '/AngularApp/src/AdminCoach/views/License/licenseWizardSetup.html' + v
            }).
            when('/help', {
                templateUrl: baseURL + '/AngularApp/src/CommonUser/views/HelpDoc/HelpPage.html' + v
            }).
            when('/licenseDetail', {
                templateUrl: baseURL + '/AngularApp/src/AdminCoach/views/License/licenseDetail.html' + v
            }).
            when('/upgradedowngrade', {
                templateUrl: baseURL + '/AngularApp/src/AdminCoach/views/License/licenseUpgradeDowngrade.html' + v
            }).
            when('/eventreportofplayer', {
                templateUrl: baseURL + '/AngularApp/src/AdminCoach/views/Reports/eventReportByUser.html' + v
            }).
            when('/errorReservation', {
                templateUrl: baseURL + '/AngularApp/src/AdminCoach/views/ErrorPages/errorReservation.html' + v
            }).
            when('/extra', {
                templateUrl: baseURL + '/AngularApp/src/AdminCoach/views/extra.html' + v
            }).
            when('/orgoccasion', {
                templateUrl: baseURL + '/AngularApp/src/AdminCoach/views/orgoccasion/orgoccasion.html' + v
            }).
            when('/gameinjuryreport', {
                templateUrl: baseURL + '/AngularApp/src/AdminCoach/views/reports/gameInjuryReport.html' + v
            }).
            when('/gameinjuryreportPrint', {
                templateUrl: baseURL + '/AngularApp/src/AdminCoach/views/reports/gameInjuryReportPrint.html' + v
            }).
            when('/playerlicense', {
                templateUrl: baseURL + '/AngularApp/src/AdminCoach/views/license/LicenseAssignToPlayer.html' + v
            }).
            when('/notificationsetting', {
                templateUrl: baseURL + '/AngularApp/src/AdminCoach/views/NotificationSetting/notificationsetting.html' + v
            }).
            when('/orgpermission', {
                templateUrl: baseURL + '/AngularApp/src/AdminCoach/views/OrgPermission/orgpermission.html' + v,
                controller: 'OrgPermissionCtrl'
            }).
            when('/eventattendeesprint', {
                templateUrl: baseURL + '/AngularApp/src/CommonUser/views/eventAttendeesPrint.html' + v
            }).
            when('/reportsalesagent', {
                templateUrl: baseURL + '/AngularApp/src/AdminCoach/views/SalesAgentComission/salesAgentComission.html' + v
                //controller: 'SalesAgentCtrl'
            }).
            when('/orgkpm', {
                templateUrl: baseURL + '/AngularApp/src/AdminCoach/views/OrgKpm/orgKpm.html' + v,
                controller: 'OrgKpmCtrl'
            }).
            when('/partners', {
                templateUrl: baseURL + '/AngularApp/src/CommonUser/views/partners.html' + v,
                controller: 'PartnerCtrl'
            }).
            otherwise({
                redirectTo: '/home/'
            });
    }]);

    app.config(['$httpProvider', function ($httpProvider) {
        $httpProvider.interceptors.push(['$q', function ($q) {
            return {
                responseError: function (rejection) {
                    if (rejection.status <= 0) {
                        console.log("Web API refused to connect !! Please make sure that your Web API is up and running..");
                    }
                    return $q.reject(rejection);
                }
                // response: function (response) {
                ////console.log(response);
                // if (response.status === 200) {
                // setTimeout(function () {
                // global.changeCoachPlayerIntoTeacherStudent();
                // }, 2000);
                // }
                // return response;
                // }
            };
        }]);
    }]);

    var resolver = function (value) {
        return {
            load: ['$q', '$location', function ($q, $location) {

                var deferred = $q.defer();

                if (localStorage['_OrgId'] && localStorage['_OrgId'] !== '0') {
                    deferred.resolve();
                } else {

                    if (localStorage._UserType === 'Coach') {
                        deferred.reject();
                        $location.url('/redirect');
                    } else {
                        deferred.resolve();
                    }
                }
                return deferred.promise;
            }]
        };
    };


    var checkCoachIsAdminOrNot = function () {
        return {
            load: ['$q', '$location', function ($q, $location) {

                var deferred = $q.defer();
                var orgId = localStorage['_OrgId'];

                if (orgId && orgId !== '0') {
                    var role = global.getMatchedPropertyByProperty(JSON.parse(localStorage._Roles).ROLELIST, 'OrganizationId', orgId, 'RoleName');
                    if (role === 'Org_Admin') {
                        deferred.resolve();
                    }
                    else {
                        deferred.reject();
                        $location.url('/error404');
                    }
                } else {
                    deferred.reject();
                    $location.url('/error404');
                }
                return deferred.promise;
            }]
        };
    };

    var checkLicensePageAccess = function () {
        return {
            load: ['$q', '$location', function ($q, $location) {

                var deferred = $q.defer();
                var orgId = localStorage['_OrgId'];

                if (orgId && orgId !== '0') {
                    var role = global.getMatchedPropertyByProperty(JSON.parse(localStorage._Roles).ROLELIST, 'OrganizationId', orgId, 'RoleName');
                    if (role === 'Org_Admin') {
                        deferred.resolve();
                    }
                    else {
                        deferred.reject();
                        $location.url('/error404');
                    }
                } else {
                    deferred.reject();
                    $location.url('/error404');
                }
                return deferred.promise;
            }]
        };
    };

    app.service('AdminCoachForGameStatService', [function () {

        var _startDate = '';
        var _endDate = '';

        this.setStartDate = function (startDate) {
            _startDate = startDate;
        };

        this.getStartDate = function () {
            return _startDate;
        };

    }]);

    app.controller('DuePaymentNotificationCtrl', ['$scope', 'API', '$http', '$rootScope', '$timeout', '$location', function ($scope, API, $http, $rootScope, $timeout, $location) {
        var _orgId = 0;
        $scope._orgName = "";
        if (localStorage._OrgId && localStorage._OrgId !== '0') {
            _orgId = parseInt(localStorage._OrgId);
        }

        var roleList = JSON.parse(localStorage['_Roles'])['ROLELIST'];
        var org = global.getMatchedPropertyByProperty(roleList, 'OrganizationId', _orgId, null);
        $scope._isAdminToShow = false;

        $scope._listOfTotalDueBills = [];
        $scope._totalPadingAmount = 0;

        var getOrgMembershipBillPlayer = function () {
            $scope._totalPadingAmount = 0;
            var model = {};
            model.OrganizationId = _orgId;
            model.DueBillOnly = true;
            model.ShowAll = 1;
            API.getWithParams('/License/GetOrgLicenseBill', model).then(function (data) {
                if (data && data.Data.OrgLicenseBillModel.length) {
                    $scope._listOfTotalDueBills = [];
                    $scope._listOfTotalDueBills = data.Data.OrgLicenseBillModel;
                    angular.forEach($scope._listOfTotalDueBills, function (item) {
                        if (item.TotalAmount && item.TotalAmount !== '0') {
                            $scope._totalPadingAmount += parseFloat(item.TotalAmount);
                        }
                    });
                }
            });

        }; getOrgMembershipBillPlayer();

        $rootScope.reCallDuePaymentNotification = function () {
            getOrgMembershipBillPlayer();
            $timeout(function () {
                if ($scope._totalPadingAmount > 0) {
                    $('.ppn-float-notification-duebill').show(500);
                } else {
                    $('.ppn-float-notification-duebill').hide(500);
                }
            }, 1000);
        };

        if (org && org.RoleName === 'Org_Admin') {
            $scope._isAdminToShow = true;
            $('.ppn-float-notification-duebill').show(500);
        }

        $scope.goToPlayerMembershipPayments = function (item) {
            location.assign(baseURL + "/admin-c#/billing");
        };

        var getCurrentOrgLicense = function () {
            API.getWithParams("/License/OrganizationActiveLicense/" + _orgId + "/true").then(function (data) {
                data = data.Data;
                if (data) {
                    var role = global.getMatchedPropertyByProperty(JSON.parse(localStorage._Roles).ROLELIST, 'OrganizationId', _orgId, 'RoleName');
                    if (role === 'Org_Admin') {
                        $('.show-license-tag').show();
                        if (data.IsTrial || data.LicenseTypeLookUpName === 'coachbasic') {
                            $('#upgradeLicenseShowHide').show();
                        } else {
                            $('#upgradeLicenseShowHide').hide();
                            if (!data.IsTrial && data.LicenseTypeLookUpName !== 'coachbasic') {
                                //$scope._licenseDtl = data;
                                $('#licenseTypeNameHolderId').text("");
                                $('#licenseTypeNameHolderId').text(data.LicenseTypeName);
                            }
                        }
                    }
                    else {
                        $('.show-license-tag').hide();
                    }
                    if (data.IsTrial) {
                        setTimeout(function () {
                            $('.trialDays').html(data.TrialRemainingDays);
                            $('#trialNotificationArea').show();
                        }, 500);

                    } else {
                        setTimeout(function () {
                            $('#trialNotificationArea').hide();
                        }, 500);
                    }

                }
            });
        }; getCurrentOrgLicense();
    }]);

    app.factory('lookupService', ['$http', function ($http) {

        var _orgId = 0;
        var _selectedSportsId = 0;
        if (localStorage._OrgId && localStorage._OrgId !== '0') {
            _orgId = parseInt(localStorage._OrgId);
        }

        if (localStorage._SelectedSportsId && localStorage._SelectedSportsId !== '0') {
            _selectedSportsId = parseInt(localStorage._SelectedSportsId);
        }
        var sdo = {
            getEventTypes: function () {
                var promise = $http({
                    method: 'GET',
                    url: apiURL + "/EventType/GetEventTypesV2?SportsId=" + _selectedSportsId + "&OrganizationId=" + _orgId
                   // data: { SportsId: _selectedSportsId, OrganizationId: _orgId }
                });
                promise.success(function (data, status, headers, conf) {
                    return data;
                });
                return promise;
            },
            getLocationList: function (orgId) {

                var promise = $http({
                    method: 'GET',
                    url: apiURL + "/Reservation/GetLocationHavingStations/" + orgId
                });
                promise.success(function (data, status, headers, conf) {
                    return data;
                });
                return promise;
            },

            ActiveLicenseList: function (orgId) {

                var promise = $http({
                    method: 'GET',
                    url: apiURL + "/License/OrganizationActiveLicense/" + orgId + "/true"
                });
                promise.success(function (data, status, headers, conf) {
                    return data;
                });
                return promise;
            }


            //getStationTypeList: function () {
            //    var promise = $http({
            //        method: 'GET',
            //        url: apiURL + "/Reservation/GetReservationLookupJSON/STATIONTYPE"
            //    });
            //    promise.success(function (data, status, headers, conf) {
            //        return data;
            //    });
            //    return promise;
            //}
        };
        return sdo;
    }]);

    app.factory('lookupSeasonTeamService', ['$http', '$location', function ($http, $location) {
        var sdo = {
            getSeasonList: function (orgId, currentSeasonId) {
                if (localStorage['_OrgId'] && localStorage['_OrgId'] !== '0') {
                    var promise = $http({
                        method: 'GET',
                        url: apiURL + '/CoachProfile/GetMyTeams/' + orgId + '/' + currentSeasonId
                    });
                    promise.success(function (data, status, headers, conf) {
                        return data;
                    });
                    return promise;
                } else {
                    if (localStorage._UserType === 'Coach') {
                        $location.url('/redirect');
                    }
                }
            }
        };
        return sdo;
    }]);


})(angular.module('AdminCoachModuleSPA'));