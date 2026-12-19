
(function (module) {

    module.controller('OrgSponsorCtrl', ['$scope', 'API', '$rootScope', function ($scope, API, $rootScope) {

        var _orgId = 0;
        var _seasonId = 0;
        if (localStorage._OrgId) {
            _orgId = localStorage._OrgId;
        }
        if (localStorage._OrgSeasonId) {
            _seasonId = localStorage._OrgSeasonId;
        };

        $scope._newSponsor = {
            SponsorId: 0,
            OrganizationId: '',
            SponsorName: '',
            SponsorAddress: '',
            PhoneNumber: '',
            Email: '',
            ContactPerson: '',
            Amount: '',
            SeasonTeamId: 0,
            SeasonTeamName: ''
        }
        $scope._seasonTeamList = [];

        var getSeasonTeamList = function () {
            //API.get('/Organization/GetCurrentSeasonTeam/' + _orgId).then(function (data) {
            //    if (data !== null && data['Teams'] !== undefined) {
            //        $scope._seasonTeamList = data['Teams'];
            //    }
            //});

            API.get('/Organization/GetTeamSelectBySeasonId/' + _seasonId).then(function (data) {
                if (data.Data) {
                    $scope._seasonTeamList = data.Data;
                }
            });
        }

        var GetSponsorList = function () {
            API.get('/OrgSettings/GetOrgSponsors/' + _orgId).then(function (data) {
                $scope.SponsorList = data;
                getSeasonTeamList();
            });
        };



        var cleanModel = function () {
            $scope._newSponsor.SponsorName = '';
            $scope._newSponsor.SponsorAddress = '';
            $scope._newSponsor.ContactPerson = '';
            $scope._newSponsor.Amount = '';
            $scope._newSponsor.Email = '';
            $scope._newSponsor.PhoneNumber = '';
            $scope._newSponsor.SponsorId = 0;
            $scope._newSponsor.SeasonTeamId = 0;
            $scope._newSponsor.SeasonTeamName = '';
        };

        $scope._addSponsor = function () {
            $scope.Title = "Add Sponsor";
            cleanModel();
            if ($scope._seasonTeamList.length > 0) {
                $scope._newSponsor.SeasonTeamId = $scope._seasonTeamList[0].SeasonTeamId;
            }
            $scope._newSponsor.SeasonTeamName = '';

            global.slideModalShow('#AddSponsorSlider', '.page-header', 'S');

        }

        $scope.AddSponsorSliderCloseBtn = function () {
            global.slideModalShow('#AddSponsorSlider', '.page-header', 'S');
            $('#AddSponsorSlider.popupSlide').attr('size', '');
        }

        $scope.AddSponsorSliderCompExp = function () {
            global.slideModalMinMax('#AddSponsorSlider', '.page-header', 'S');

        }

        $scope.updateSponsor = function (item) {
            $scope.Title = "Update Sponsor";
            cleanModel();
            angular.copy(item, $scope._newSponsor);
            $scope._newSponsor.SeasonTeamName = '';
            global.slideModalShow('#AddSponsorSlider', '.page-header', 'S');
        };

        $scope._saveSponsor = function () {
            var isValid = true;
            $scope._newSponsor.OrganizationId = _orgId;
            $scope._newSponsor.SeasonTeamId = $scope._newSponsor.SeasonTeamId ? $scope._newSponsor.SeasonTeamId : 0;

            API.post('/organization/OrgSponsorUpdate  ', JSON.stringify($scope._newSponsor)).then(function (data) {
                GetSponsorList();
                global.slideModalShow('#AddSponsorSlider', '.page-header', 'S');
                $('#AddSponsorSlider.popupSlide').attr('size', '');
            });
        }

        $scope.deleteSponsor = function (SponsorId) {
            if (confirm('Do you want to delete?')) {
                API.delete("/OrgSettings/DelSponsor/" + SponsorId).then(function (data) {
                    GetSponsorList();
                });
            }
        };

        $rootScope.getSponsor = function () {
            GetSponsorList();
        };
    }]);

})(angular.module('AdminCoachModuleSPA'));