

(function (module) {

    module.controller('TeamRosterApprovalCtrl', ['$scope', 'API', '$location', '$window', 'dialogService', '$interval',
    function ($scope, API, $location, $window, dialogService, $interval) {

        $window.document.title = "Roster Approval";

        var _orgId = 0;
        if (localStorage['_OrgId'] && localStorage['_OrgId'] !== '0') {
            _orgId = localStorage['_OrgId'];
        }

        var isOrgAdmin = false;
        try {
            var roleList = JSON.parse(localStorage['_Roles'])['ROLELIST'];
            var currentRole = global.getMatchedPropertyByProperty(roleList, 'OrganizationId', parseInt(_orgId), 'RoleName');
            if (currentRole === 'Org_Admin' || currentRole === 'Org_Executive') {
                isOrgAdmin = true;
            }
        } catch (e) {
            console.log('Permission denied.');
        }

        var _sportsID = 0;
        $scope._sportsName = '';
        if (localStorage.UserType == 'Coach') {
            if (localStorage._OrgSportsId && localStorage._OrgSportsId !== '0') {
                _sportsID = localStorage._OrgSportsId;
                $scope._sportsName = localStorage._OrgSportsName;
            }
        }

        $scope._seasonTeamList = [];
        $scope.dummyImage = baseURL + '/Content/assets/images/ppn/user.jpg';
        $scope.rosterStatus = '';
        
        var initRosterApprovalObj = function () {
            $scope._seasonTeamObj = {
                SeasonTeamId: 0,
                RosterStatus: '',
                Notes: '',
                Notify: false
            }
        }
        initRosterApprovalObj();

        $interval(function () {
            $scope.currentDate = moment(new Date()).format('MMMM Do YYYY, h:mm:ss a');
        }, 1000);

        var getRosterList = function () {
            API.get('/organization/GetRosterApproval/' + _orgId, { ShowLoader: true }).then(function (data) {
                //console.log(data);
                $scope._seasonTeamList = [];
                $scope.rosterStatus = '';
                $scope._seasonTeamList = data;
            });
        }

        $scope.OnRosterStatusChange = function (seasonTeamId, status) {
            $scope._seasonTeamObj.SeasonTeamId = seasonTeamId;
            $scope._seasonTeamObj.RosterStatus = status;
            $('#rosterStatusNoteModal').modal('show');
        }

        getRosterList();

        $scope._saveRosterStatus = function () {

            var saveObj = {
                SeasonTeamId: $scope._seasonTeamObj.SeasonTeamId,
                RosterStatus: $scope._seasonTeamObj.RosterStatus,
                Notes: $scope._seasonTeamObj.Notes,
                Notify: $scope._seasonTeamObj.Notify
            };
            
            var callRosterApproveApi = function () {
                API.post('/organization/TeamRosterApprovalUpdate', JSON.stringify(saveObj)).then(function (data) {
                    $scope._seasonTeamObj = {
                        SeasonTeamId: 0,
                        RosterStatus: '',
                        Notes: '',
                        Notify: false
                    }
                    getRosterList();
                    $('#rosterStatusNoteModal').modal('hide');
                    //location.reload(true);
                });
            };

            if (isOrgAdmin) {
                dialogService.showDialog('Notification confirmation', 'Do you want to notify the assigned coaches and players about this team roster?')
                .then(function () {
                    saveObj.Notify = true;
                    callRosterApproveApi();
                }, function () {
                    saveObj.Notify = false;
                    callRosterApproveApi();
                });
            }
            else {
                callRosterApproveApi();
            }

        }

        $scope.gotoSeasonTeamRoster = function (seasonTeamId) {
            var sportsName = '';
            if ($scope._sportsName == 'soccer') {
                sportsName = 'soccer';
            }
            $location.url('/teamroster' + sportsName + '?seasonTeamId=' + seasonTeamId);
        }

        $scope._cancelRosterStatusNoteDialog = function () {
            $('#rosterStatusNoteModal').modal('hide');
            $scope.rosterStatus = "";
            $("#btnRadio .active").removeClass("active");
            //console.log();
            initRosterApprovalObj();
        }

    }]);

})(angular.module('AdminCoachModuleSPA'));