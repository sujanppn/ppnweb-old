(function (module) {

    module.controller('SetOrganizationSportsCtrl', ['$scope', 'API', '$window', function ($scope, API, $window) {

        var currentSports = '';       
        if (localStorage._OrgSportsName) {
            currentSports = localStorage._OrgSportsName;
        }
        $scope.sport = currentSports;

        //$scope.isShowReservationTab = false;
        //global.getOrgReservationEnableFlag().done(function (res) {
        //    var rolelist = res.data.ROLELIST;
        //    var currentOrg = global.getMatchedPropertyByProperty(rolelist, 'OrganizationId', localStorage['_OrgId'], null);
        //    var enableReservation = currentOrg ? currentOrg.EnableStationReservation : 0;
        //    if (enableReservation && enableReservation !== '0') {
        //        $scope.isShowReservationTab = true;
        //    }
        //});

    }]);

})(angular.module('AdminCoachModuleSPA'));