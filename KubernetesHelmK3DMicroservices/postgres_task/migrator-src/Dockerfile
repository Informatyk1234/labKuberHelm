FROM golang:1.20.10-alpine3.18 AS build

WORKDIR /program

COPY go.mod main.go ./

RUN go mod tidy && \
    CGO_ENABLED=0 go build -ldflags="-s -w" -o /bin/program
    
FROM scratch

WORKDIR /migrate

COPY --from=build /bin/program /bin/program

ENTRYPOINT ["/bin/program"]
