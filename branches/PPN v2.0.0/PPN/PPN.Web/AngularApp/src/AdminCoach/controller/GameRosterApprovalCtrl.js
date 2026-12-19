

(function (module) {

    module.controller('GameRosterApproval', ['$scope', 'API', '$interval', '$window', '$location', 'dialogService',
        function ($scope, API, $interval, $window, $location, dialogService) {
        
        $window.document.title = "Game Roster Approval";
        var _orgId = 0;
        if (localStorage['_OrgId'] && localStorage['_OrgId'] !== '0') {
            _orgId = parseInt(localStorage['_OrgId']);
        }
        var _orgSeasonId = 0;
        if (localStorage['_OrgSeasonId'] && localStorage['_OrgSeasonId'] !== '0') {
            _orgSeasonId = parseInt(localStorage['_OrgSeasonId']);
        }

        var _sportsID = 0;
        $scope._sportsName = '';
        if (localStorage._UserType == 'Coach') {
            if (localStorage._OrgSportsId && localStorage._OrgSportsId !== '0') {
                _sportsID = localStorage._OrgSportsId;
                $scope._sportsName = localStorage._OrgSportsName;
            }
        }
        else if (localStorage._UserType == 'Player') {
            if (localStorage._SelectedSportsId && localStorage._SelectedSportsId !== '0') {
                _sportsID = localStorage._SelectedSportsId;
                $scope._sportsName = localStorage._SelectedSportsName;
            }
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

        $scope.rosterStatus = "";
        var initRosterApprovalObj = function () {
            $scope._objGameRosterApproval = {
                GameRosterId: 0,
                RosterStatus: '',
                Notes: '',
                Notify: false
            }
        };
        initRosterApprovalObj();

        $scope._gameRosterApprovalList = [];

        $interval(function () {
            $scope.currentDate = moment(new Date()).format('MMMM Do YYYY, h:mm:ss a');
        }, 1000);
        //$scope.currentDate = moment(new Date()).format('MMMM Do YYYY, h:mm:ss a');


        $scope.dummyImage = baseURL + '/Content/assets/images/ppn/user.jpg';

        var getGameRosterList = function () {
            API.get('/organization/GetGameRosterApprovalList/' + _orgId + '/' + _orgSeasonId, { ShowLoader: true }).then(function (data) {
                $scope._gameRosterApprovalList = data;
            });
        }

        if (_orgId) {
            getGameRosterList();
        }

        $scope.OnRosterStatusChange = function (gameRosterId, status) {
            $scope._objGameRosterApproval.GameRosterId = gameRosterId;
            $scope._objGameRosterApproval.RosterStatus = status;            
            $('#rosterStatusNoteModal').modal('show');
        }

        $scope._saveRosterStatus = function () {

            var saveObj = {
                GameRosterId: $scope._objGameRosterApproval.GameRosterId,
                RosterStatus: $scope._objGameRosterApproval.RosterStatus,
                Notes: $scope._objGameRosterApproval.Notes,
                Notify: false
            };

            var callRosterApproveApi = function () {
                API.post('/organization/GameRosterApprovalUpdate', JSON.stringify(saveObj)).then(function (data) {                    
                    getGameRosterList();
                    $('#rosterStatusNoteModal').modal('hide');
                    initRosterApprovalObj();
                });
            };

            if (isOrgAdmin) {
                dialogService.showDialog('Notification confirmation', 'Do you want to notify the assigned members about this team roster?')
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

        $scope._cancelRosterStatusNoteDialog = function () {            
            $('#rosterStatusNoteModal').modal('hide');
            $scope.rosterStatus = "";
            $("#btnRadio .active").removeClass("active");
            //console.log();
            initRosterApprovalObj();
        }

        $scope.gotoGameRoster = function (eventMetaId, seasonTeamId) {

            //closing the previously opened scheduler slider
            if (global.openedSliderQue.length > 0) {
                global.slideModalShow('#TestSchedularSlider', '.page-header', 'L');
            }

            if ($scope._sportsName !== 'baseball' && $scope._sportsName !== 'soccer') {
                alert("We are working on it.");
                return;
            }
            var sportsName = '';
            if ($scope._sportsName == 'soccer') {
                sportsName = 'soccer';
            }
            $location.url('/gameroster' + sportsName + '?eid=' + eventMetaId + '&sid' + seasonTeamId);
        }

    }]);

})(angular.module('AdminCoachModuleSPA'));