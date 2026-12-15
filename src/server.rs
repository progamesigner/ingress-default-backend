use {
    crate::{
        env::Env,
        handler::{handler, healthz, metrics, statusz},
        state::State,
    },
    actix_web::{
        middleware::Logger,
        web::{to, Data, ServiceConfig},
        App, HttpServer,
    },
    futures::future::{join, FutureExt},
    std::io::Result,
};

fn configure_service(config: &mut ServiceConfig) {
    config.default_service(to(handler));
}

pub async fn start() -> Result<()> {
    let (service_state, metric_state) = State::new();

    let (service_data, metric_data) = (Data::new(service_state), Data::new(metric_state));

    let metric_server = HttpServer::new(move || {
        App::new()
            .app_data(metric_data.clone())
            .route("/healthz", to(healthz))
            .route("/metrics", to(metrics))
            .route("/statusz", to(statusz))
    })
    .bind(Env::parse_metric_address())?
    .run();

    let service_server = HttpServer::new(move || {
        App::new()
            .app_data(service_data.clone())
            .configure(configure_service)
            .wrap(Logger::default())
    })
    .bind(Env::parse_service_address())?
    .run();

    join(metric_server, service_server)
        .map(|(_, _)| Ok(()))
        .await
}

#[cfg(test)]
mod tests {
    use super::*;
    use actix_web::{http::StatusCode, test};

    #[actix_web::test]
    async fn serves_default_backend_for_any_path() {
        let (state, _) = State::new();
        let app = test::init_service(
            App::new()
                .app_data(Data::new(state))
                .configure(configure_service),
        )
        .await;

        for path in ["/", "/missing/nested"] {
            let request = test::TestRequest::with_uri(path)
                .insert_header(("X-Code", "503"))
                .to_request();
            let response = test::call_service(&app, request).await;
            assert_eq!(response.status(), StatusCode::SERVICE_UNAVAILABLE);
            assert_eq!(response.headers().get("content-type").unwrap(), "text/html");
            assert!(!test::read_body(response).await.is_empty());
        }
    }
}
