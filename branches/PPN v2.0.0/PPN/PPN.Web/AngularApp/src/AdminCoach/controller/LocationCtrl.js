
(function (module) {

    module.controller('LocationCtrl', ['$scope', 'API', '$compile', '$window', '$location', '$timeout',
        function ($scope, API, $compile, $window, $location, $timeout) {
            window.document.title = "Location";
            var path;

            var _orgId = 0;

            if (localStorage._OrgId && localStorage._OrgId !== '0') {
                _orgId = localStorage._OrgId;
            }

            $scope.LocationList = [];
            $scope._searchLocation = null;
            $scope._showAllLocation = false;

            var init = function () {

                path = $location.search();
                try {
                    //var opr = path.opr;
                    if (path.opr != null && path.opr != '') {

                        if (path.opr == 'add') {
                            setTimeout(function () { $scope.$broadcast('openLocationEntrySlider', { 'isOpenLocationSetup': true }); }, 500);

                        }

                        if (path.opr == 'edit') {
                            setTimeout(function () { $scope.$broadcast('openEditLocationEntrySlider', { 'locationId': path.LocId }); }, 500);
                        }

                    }

                } catch (e) {

                    console.log('exception:-' + e);
                }

            }; init();

            $scope.addNewLocation = function () {

                var redirect = '/location?opr=add';
                $location.url(redirect);
                init();
            };

            $scope.editLocation = function (locationId) {

                var redirect = '/location?opr=edit&LocId=' + locationId;
                $location.url(redirect);
                init();

            };
            $scope.deleteLocation = function (locationId) {

                if (confirm("The location might be used in events and it also be delete from events ! Are you sure want to delete it ? ")) {

                    API.post("/Location/DeleteLocation", locationId).then(function (data) {

                        $scope.getListOfLocation();

                    }, function (e) {

                        console.log(e);

                    });
                }

            };

            $scope.getListOfLocation = function () {
                var params = { searchText: $scope._searchLocation || null };

                API.getWithParams("/Location/GetLocations/" + _orgId + '/' + $scope._showAllLocation, params, true).then(function (data) {
                    $scope.LocationList = data.Data;
                }, function (e) {
                    console.log(e);
                });

            };
            $scope.getListOfLocation();
            
            $scope.SetJerseyNumberCloseBtn = function () {
                //slideOn('#performanceCenter', '.page-header');
                global.slideModalShow('#SetJerseyNumber', '.page-header', 'S');
                $('#SetJerseyNumber.popupSlide').removeAttr('size');

            };

            $scope.SetJerseyNumberCompExp = function () {
                //slideOn('#performanceCenter', '.page-header');
                global.slideModalMinMax('#SetJerseyNumber', '.page-header');
            };

            $scope.expTemplateSettingSlider = function () {
                global.slideModalMinMax('#templateSetting', '.page-header');
            };
            global.sliderResize();

            var refreshLocationGrid = function () {
                $scope.getListOfLocation();
            }

            //Station
            $scope._viewStationsByLocation = function (locationId) {
                $scope.$broadcast("openStationListSlider", { LocationId: locationId }, refreshLocationGrid);
            }

            //$scope.isShowStations = false;
            //global.getOrgReservationEnableFlag().done(function (res) {
            //    var rolelist = res.data.ROLELIST;
            //    var currentOrg = global.getMatchedPropertyByProperty(rolelist, 'OrganizationId', parseInt(localStorage['_OrgId']), null);
            //    var enableReservation = currentOrg ? currentOrg.EnableStationReservation : 0;
            //    if (enableReservation && enableReservation !== '0') {
            //        $scope.isShowStations = true;
            //    }
            //});

        }]);

})(angular.module('AdminCoachModuleSPA'));
