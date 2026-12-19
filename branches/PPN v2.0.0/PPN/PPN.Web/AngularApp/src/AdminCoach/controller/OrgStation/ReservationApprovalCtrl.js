
(function (module) {

    module.controller('ReservationApprovalCtrl', ['$scope', 'API', '$window', 'dialogService', 'localStorageService', 'alertService',
    function ($scope, API, $window, dialogService, localStorageService, alertService) {

        $window.document.title = "Reservation Approval";
        var _orgId = localStorageService.getOrgId();
        $scope.dummyImage = baseURL + '/Content/assets/images/ppn/user.jpg';
        $scope.myApiUrl = apiBaseURL;

        $scope._reservationApprovalList = [];

        var getReservationApprovalList = function () {
            API.get('/Reservation/GetReservationApprovalList/' + _orgId, { ShowLoader: true }).then(function (data) {
                $scope._reservationApprovalList = data.Data;
            });
        }
        getReservationApprovalList();

        $scope._processRequest = function (requestId, requestStatusId) {
            if (!requestId) {
                alertService.showDialog("Error", "Request is invalid.")
                return;
            }
            else if (requestStatusId != 2 && requestStatusId != 3) {
                alertService.showDialog("Error", "Request status invalid.")
                return;
            }
            // 2 => Approve, 3 => Reject
            dialogService.showDialog("Confirmation", "Are your sure?").then(function (res) {

                var saveObj = {
                    RequestId: requestId,
                    RequestStatus: requestStatusId
                }

                API.post("/Reservation/ReservationApproveReject", JSON.stringify(saveObj)).then(function (data) {
                    getReservationApprovalList();
                });

            });
        }

    }]);

})(angular.module('AdminCoachModuleSPA'));