
(function (module) {

    module.controller('OrgTickerCtrl', ['$scope', 'API', '$rootScope', function ($scope, API, $rootScope) {
        $scope._OrgTicker = {
            EventTickerId: 0,
            UserTimezone: global.userTimezoneOffset,
            OrganizationId: 0,
            SeasonTeamId: null,
            TickerData: '',
            StartDate: '',
            ValidUpto: ''
        };

        var GetOrgId = function () {
            if (localStorage._OrgId && localStorage._OrgId !== '0') {
                $scope._OrgTicker.OrganizationId = localStorage._OrgId;
            }
        };


        var GetTickerList = function () {
            API.get('/Organization/GetTicker/' + global.userTimezoneOffset + '/' + $scope._OrgTicker.OrganizationId).then(function (data) {
                $scope.TickerList = data
            });
        };


        var cleanModel = function () {
            $scope._OrgTicker.TickerData = '';
            $scope._OrgTicker.StartDate = '';
            $scope._OrgTicker.ValidUpto = '';
            $scope._OrgTicker.EventTickerId = 0;
            $scope._OrgTicker.SeasonTeamId = null;
        };

        $scope.AddForm = function () {
            cleanModel();
            $scope.TitleName = "Add Ticker";
            global.slideModalShow('#AddTickerSlider', '.page-header', 'S');
        };
        $scope.AddTickerSliderCloseBtn = function () {
            global.slideModalShow('#AddTickerSlider', '.page-header', 'S');
            $('#AddTickerSlider.popupSlide').attr('size', '');
        }

        $scope.AddTickerSliderCompExp = function () {
            global.slideModalMinMax('#AddTickerSlider', '.page-header', 'S');
        }

        $scope.UpdateTicker = function (item) {
            //cleanModel();
            $scope.TitleName = "Update Ticker";
            angular.copy(item, $scope._OrgTicker)
            var sDate = $scope._OrgTicker.StartDate;
            var vDate = $scope._OrgTicker.ValidUpto
            $scope._OrgTicker.StartDate = moment(sDate).format('MM/DD/YYYY');
            $scope._OrgTicker.ValidUpto = moment(vDate).format('MM/DD/YYYY');
            //   $('#add-ticker').modal('show');
            global.slideModalShow('#AddTickerSlider', '.page-header', 'S');

        };
        $scope.tickerSubmit = function () {
            //$scope._OrgTicker.OrganizationId = 1060;
            //$scope._OrgTicker.OrganizationId = 1060;
            API.post('/Organization/UpdateTicker', JSON.stringify($scope._OrgTicker)).then(function (data) {
                GetTickerList();
                global.slideModalShow('#AddTickerSlider', '.page-header', 'S');
                $('#AddTickerSlider.popupSlide').attr('size', '');
            });
        };

        $scope.deleteTicker = function (EventTickerId) {

            if (confirm('Do you want to delete?')) {
                API.delete("/Organization/DelTicker/" + EventTickerId).then(function (data) {
                    GetTickerList();

                });
            }
        }

        $rootScope.getTicker = function () {
            GetOrgId();
            GetTickerList();
        };

    }]);

})(angular.module('AdminCoachModuleSPA'));
