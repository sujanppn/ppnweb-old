(function (module) {

    module.controller('MvPaymentSuccessCtrl', ['$scope', '$routeParams', 'API', '$compile', '$location', '$timeout', '$filter', 'CommonLookupService', 'sharedDataService', function ($scope, $routeParams, API, $compile, $location, $timeout, $filter, CommonLookupService, sharedDataService) {


        $timeout(function () {
            $('#confirmAlertModal').modal('hide');
        }, 200);

        setTimeout(function () {
            try {
                PPN.setToolbarTitle("Payment Success");
            } catch (e) {
            }
        }, 100);

        $scope._confirmationNumber = {};

        var successData = sharedDataService.getData();

        if (!global.isEmpty(successData)) {
            $scope._confirmationNumber = successData;
        } else {
            $location.path('/eventdetail/' + $routeParams.eventMetaId);
        }

        $scope.evtPaymentMsgSliderCloseBtn = function () {
			
            sharedDataService.resetData();
           $location.path('/eventdetail/' + $routeParams.eventMetaId);
            //PPN.exitEventDetail();
            // window.location.replace(baseUrl + /eventdetail/ + $routeParams.eventMetaId);
        };

        $scope.goEventDetailPage = function () {
            $location.path('/eventdetail/' + $routeParams.eventMetaId);
        };

    }]);

})(angular.module('MobileViewModule'));