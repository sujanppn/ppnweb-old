

(function (app) {

    var mv = '?v=1.125';

    app.config(['$routeProvider', function ($routeProvider) {
        $routeProvider.
            //when('/eventdetail/:eventMetaId', {
            //    templateUrl: baseURL + '/MobileViewAngularApp/src/MobileView/views/MvActivityEntry.html' + mv
            //}).
            when('/eventdetail/:eventMetaId', {
                templateUrl: baseURL + '/MobileViewAngularApp/src/MobileView/views/MvEventDetail.html' + mv
            }).
            when('/event/signup/:eventMetaId/:autoSingVal/:willPayByCash/:multipleEvents/:attendeesTotalFee', {
                templateUrl: baseURL + '/MobileViewAngularApp/src/MobileView/views/MvEventPayment.html' + mv
            }).
            when('/payment/success/:eventMetaId', {
                templateUrl: baseURL + '/MobileViewAngularApp/src/MobileView/views/MvEventPaymentSuccess.html' + mv
            }).
            when('/billing/address/:eventMetaId/:autoSingVal/:billingAddressLenght/:willPayByCash/:multipleEvents/:attendeesTotalFee', {
                templateUrl: baseURL + '/MobileViewAngularApp/src/MobileView/views/MvBillingAddress.html' + mv
            }).
            when('/program/execute/:eventMetaId', {
                templateUrl: baseURL + '/MobileViewAngularApp/src/MobileView/views/MvProgramExecute.html' + mv
            }).
            //when('/program/executecoach/:eventMetaId/:pbTemplateId', {
            //    templateUrl: baseURL + '/MobileViewAngularApp/src/MobileView/views/MvProgramExecuteCoach.html' + mv
            //}).
            when('/program/executecoach/:eventMetaId/:pbTemplateId', {
                templateUrl: baseURL + '/MobileViewAngularApp/src/MobileView/views/MvProgramExecuteCoachV2.html' + mv
            }).
            when('/program/mvdummy/coach/', {
                templateUrl: baseURL + '/MobileViewAngularApp/src/MobileView/views/MvDummy.html' + mv
            }).
            when('/report/injury/', {
                templateUrl: baseURL + '/MobileViewAngularApp/src/MobileView/views/MvInjuryReport.html' + mv
            }).
            when('/report/survey/', {
                templateUrl: baseURL + '/MobileViewAngularApp/src/MobileView/views/MvSurveyReport.html' + mv
            }).
            when('/report/evaluation/', {
                templateUrl: baseURL + '/MobileViewAngularApp/src/MobileView/views/MvEvaluationReport.html' + mv
               // templateUrl: baseURL + '/MobileViewAngularApp/src/MobileView/views/MvPlayerEvaluationReport.html' + mv

            }).
            when('/report/demo/', {
                  templateUrl: baseURL + '/MobileViewAngularApp/src/MobileView/views/Demo.html' + mv
            }).
            when('/activity/entry/', {
                templateUrl: baseURL + '/MobileViewAngularApp/src/MobileView/views/MvActivityEntry.html' + mv
            }).
           otherwise({
               redirectTo: '/eventdetail'
           });
    }]);
})(angular.module('MobileViewModule'));